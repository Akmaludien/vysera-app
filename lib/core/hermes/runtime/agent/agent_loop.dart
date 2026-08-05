import 'dart:async';

import '../../../ai/network/gateway/llm_gateway.dart';
import '../../../ai/models/ai_request.dart';
import '../../plugins/plugin_executor.dart';
import '../chaining/tool_chain.dart';
import '../models/retry_policy.dart';
import '../models/workflow_definition.dart';
import '../models/workflow_exception.dart';
import '../models/workflow_execution_mode_enum.dart';
import '../models/workflow_run.dart';
import '../models/workflow_status.dart';
import '../models/workflow_step_definition.dart';
import '../models/workflow_step_run.dart';
import '../parallel/parallel_executor.dart';
import '../retry/retry_handler.dart';
import '../state/workflow_state_machine.dart';

/// The agent loop: executes a workflow definition step-by-step.
///
/// Responsibilities:
///   * **Multi-step orchestration** — runs a [WorkflowDefinition] against a
///     [WorkflowRun], respecting sequential / parallel / boundedParallel modes.
///   * **Tool chaining** — injects previous step outputs into subsequent step
///     params via [ToolChain].
///   * **Retries** — applies per-step retry policies via [RetryHandler].
///   * **Parallel execution** — fans out independent steps via [ParallelExecutor].
///   * **Checkpoints** — records a [WorkflowCheckpoint] after each step so the
///     run can be resumed.
///   * **Cancellation** — checks the run's cancellation flag between steps.
///   * **Conditionals** — supports `condition` steps that branch.
///
/// The loop executes **one run at a time** and is safe to share; concurrent
/// runs are supported by the runtime orchestrator.
class AgentLoop {
  final PluginExecutor pluginExecutor;
  final LLMGateway? llmGateway;
  final RetryHandler retryHandler;
  final ParallelExecutor parallelExecutor;
  final ToolChain toolChain;

  AgentLoop({
    required this.pluginExecutor,
    this.llmGateway,
    this.retryHandler = const RetryHandler(),
    ParallelExecutor? parallelExecutor,
    ToolChain? toolChain,
  })  : parallelExecutor = parallelExecutor ?? ParallelExecutor(),
        toolChain = toolChain ?? ToolChain();

  /// Executes [definition] against [run]. Returns the completed run.
  Future<WorkflowRun> run({
    required WorkflowDefinition definition,
    required WorkflowRun run,
    FutureOr<void> Function(WorkflowRun run, String stepId)? onCheckpoint,
  }) async {
    if (run.status == WorkflowRunStatus.cancelled) {
      throw WorkflowCancelledException(run.id);
    }

    WorkflowStateMachine.transition(run, WorkflowRunStatus.running);

    // Gather steps to execute: skip steps already completed (resume path).
    final pendingSteps = definition.steps
        .where((s) => !_isStepFinished(run, s.id))
        .toList();

    if (pendingSteps.isEmpty) {
      WorkflowStateMachine.transition(run, WorkflowRunStatus.completed);
      return run;
    }

    final outputs = <String, dynamic>{};
    // Rehydrate outputs from already-completed steps (resume).
    for (final step in definition.steps) {
      final stepRun = run.stepRun(step.id);
      if (stepRun?.status == WorkflowStepStatus.completed && stepRun!.result != null) {
        outputs[step.id] = stepRun.result;
      }
    }

    try {
      switch (definition.executionMode) {
        case WorkflowExecutionMode.sequential:
          await _runSequential(
            definition,
            run,
            pendingSteps,
            outputs,
            onCheckpoint: onCheckpoint,
          );
        case WorkflowExecutionMode.parallel:
          await _runParallel(
            definition,
            run,
            pendingSteps,
            outputs,
            maxConcurrency: definition.maxConcurrency,
            onCheckpoint: onCheckpoint,
          );
        case WorkflowExecutionMode.boundedParallel:
          await _runParallel(
            definition,
            run,
            pendingSteps,
            outputs,
            maxConcurrency: definition.maxConcurrency,
            onCheckpoint: onCheckpoint,
          );
      }

      if (run.cancellationRequested) {
        WorkflowStateMachine.transition(run, WorkflowRunStatus.cancelled);
      } else {
        run.output = outputs;
        WorkflowStateMachine.transition(run, WorkflowRunStatus.completed);
      }
    } on WorkflowCancelledException {
      WorkflowStateMachine.transition(run, WorkflowRunStatus.cancelled);
    } catch (e) {
      run.error = e.toString();
      WorkflowStateMachine.transition(run, WorkflowRunStatus.failed);
      rethrow;
    }

    return run;
  }

  // ── Sequential ────────────────────────────────────────────────────────

  Future<void> _runSequential(
    WorkflowDefinition definition,
    WorkflowRun run,
    List<WorkflowStepDefinition> steps,
    Map<String, dynamic> outputs, {
    required FutureOr<void> Function(WorkflowRun run, String stepId)?
        onCheckpoint,
  }) async {
    for (final step in steps) {
      _throwIfCancelled(run);
      final result = await _executeStep(definition, run, step, outputs);
      if (step.type != WorkflowStepType.parallel) {
        outputs[step.id] = result;
      }
      await onCheckpoint?.call(run, step.id);
    }
  }

  // ── Parallel ──────────────────────────────────────────────────────────

  Future<void> _runParallel(
    WorkflowDefinition definition,
    WorkflowRun run,
    List<WorkflowStepDefinition> steps,
    Map<String, dynamic> outputs, {
    required int maxConcurrency,
    required FutureOr<void> Function(WorkflowRun run, String stepId)?
        onCheckpoint,
  }) async {
    // Partition steps into independent groups: parallelizable steps can run
    // concurrently; non-parallelizable steps (or those chaining from a
    // previous step) act as barriers.
    final groups = <List<WorkflowStepDefinition>>[[]];
    for (final step in steps) {
      final lastGroup = groups.last;
      final canParallelize = step.parallelizable &&
          !step.chainFromPrevious &&
          lastGroup.isNotEmpty;
      if (!canParallelize && lastGroup.isNotEmpty) {
        groups.add([]);
      }
      groups.last.add(step);
    }

    final executor = ParallelExecutor(concurrency: maxConcurrency);

    for (final group in groups) {
      _throwIfCancelled(run);
      if (group.length == 1) {
        final step = group.first;
        final result = await _executeStep(definition, run, step, outputs);
        if (step.type != WorkflowStepType.parallel) {
          outputs[step.id] = result;
        }
        await onCheckpoint?.call(run, step.id);
        continue;
      }

      final operations = <String, Future<dynamic> Function()>{
        for (final step in group)
          step.id: () => _executeStep(definition, run, step, outputs),
      };
      final parallelResult = await executor.runAll(operations, failFast: false);
      for (final step in group) {
        if (step.type == WorkflowStepType.parallel) continue;
        if (parallelResult.results.containsKey(step.id)) {
          outputs[step.id] = parallelResult.results[step.id];
        }
        await onCheckpoint?.call(run, step.id);
      }
      if (parallelResult.hasErrors) {
        final firstError = parallelResult.errors.values.first;
        throw WorkflowStepException('Parallel step failed: $firstError');
      }
    }
  }

  // ── Step execution ────────────────────────────────────────────────────

  Future<dynamic> _executeStep(
    WorkflowDefinition definition,
    WorkflowRun run,
    WorkflowStepDefinition step,
    Map<String, dynamic> outputs,
  ) async {
    _throwIfCancelled(run);

    final stepRun = run.addStepRun(step.id);
    WorkflowStateMachine.transitionStep(stepRun, WorkflowStepStatus.inProgress);

    try {
      switch (step.type) {
        case WorkflowStepType.tool:
          return await _executeToolStep(definition, run, step, stepRun, outputs);
        case WorkflowStepType.llm:
          return await _executeLlmStep(step, stepRun);
        case WorkflowStepType.parallel:
          return await _executeParallelStep(definition, run, step, stepRun, outputs);
        case WorkflowStepType.condition:
          return _executeConditionStep(definition, run, step, stepRun, outputs);
      }
    } catch (e) {
      WorkflowStateMachine.transitionStep(stepRun, WorkflowStepStatus.failed);
      stepRun.error = e.toString();
      if (step.critical) {
        rethrow;
      }
      return null;
    }
  }

  Future<dynamic> _executeToolStep(
    WorkflowDefinition definition,
    WorkflowRun run,
    WorkflowStepDefinition step,
    WorkflowStepRun stepRun,
    Map<String, dynamic> outputs,
  ) async {
    final previousOutput = _previousOutput(definition, run, step, outputs);
    final params = toolChain.buildParams(step, previousOutput, outputs);

    final result = await retryHandler.runWithRetry(
      () async {
        final execution = await pluginExecutor.execute(step.action, params);
        if (!execution.success) {
          throw WorkflowStepException(
            'Tool "${step.action}" failed: ${execution.error} '
            '(${execution.errorType.name})',
          );
        }
        return execution.data;
      },
      policy: _retryPolicyFor(definition, step),
      onRetry: (attempt, error) {
        stepRun.retryCount = attempt + 1;
        stepRun.error = error.toString();
        WorkflowStateMachine.transitionStep(stepRun, WorkflowStepStatus.inProgress);
      },
    );

    WorkflowStateMachine.transitionStep(stepRun, WorkflowStepStatus.completed);
    stepRun.result = result;
    run.completedSteps++;
    return result;
  }

  Future<dynamic> _executeLlmStep(
    WorkflowStepDefinition step,
    WorkflowStepRun stepRun,
  ) async {
    final gateway = llmGateway;
    if (gateway == null) {
      throw const WorkflowStepException('LLM step requires an LLMGateway');
    }
    final prompt = step.params['prompt'] as String? ?? step.action;
    final systemPrompt = step.params['systemPrompt'] as String?;
    final request = AIRequest(
      prompt: prompt,
      systemPrompt: systemPrompt,
      metadata: {'workflowStep': step.id},
    );
    final response = await gateway.generate(request);
    WorkflowStateMachine.transitionStep(stepRun, WorkflowStepStatus.completed);
    stepRun.result = response.text;
    return response.text;
  }

  Future<dynamic> _executeParallelStep(
    WorkflowDefinition definition,
    WorkflowRun run,
    WorkflowStepDefinition step,
    WorkflowStepRun stepRun,
    Map<String, dynamic> outputs,
  ) async {
    // A `parallel` step fans out to its children (which must exist in the
    // definition). Children run with bounded parallelism.
    final children = step.children
        .map((id) => definition.stepById(id))
        .whereType<WorkflowStepDefinition>()
        .toList();
    if (children.isEmpty) {
      WorkflowStateMachine.transitionStep(stepRun, WorkflowStepStatus.skipped);
      return null;
    }

    final executor = ParallelExecutor(concurrency: definition.maxConcurrency);
    final operations = <String, Future<dynamic> Function()>{
      for (final child in children)
        child.id: () => _executeStep(definition, run, child, outputs),
    };
    final parallelResult = await executor.runAll(operations, failFast: false);
    for (final child in children) {
      if (parallelResult.results.containsKey(child.id)) {
        outputs[child.id] = parallelResult.results[child.id];
      }
    }
    WorkflowStateMachine.transitionStep(stepRun, WorkflowStepStatus.completed);
    stepRun.result = parallelResult.results;
    return parallelResult.results;
  }

  Future<dynamic> _executeConditionStep(
    WorkflowDefinition definition,
    WorkflowRun run,
    WorkflowStepDefinition step,
    WorkflowStepRun stepRun,
    Map<String, dynamic> outputs,
  ) async {
    final condition = step.params['condition'] as String? ?? '';
    final previousOutput = _previousOutput(definition, run, step, outputs);

    final branch = _evaluateCondition(condition, previousOutput, outputs);
    final nextStepId = step.branches[branch] ?? step.branches['default'];

    if (nextStepId != null) {
      // Execute the branch target inline (follow the branch).
      final target = definition.stepById(nextStepId);
      if (target != null) {
        WorkflowStateMachine.transitionStep(stepRun, WorkflowStepStatus.completed);
        stepRun.result = {'branch': branch, 'next': nextStepId};
        final result = await _executeStep(definition, run, target, outputs);
        // The branch target is a separate step; record its id in order.
        outputs[target.id] = result;
        return {'branch': branch, 'next': nextStepId, 'result': result};
      }
    }

    WorkflowStateMachine.transitionStep(stepRun, WorkflowStepStatus.skipped);
    stepRun.result = {'branch': branch ?? 'none', 'next': null};
    return null;
  }

  String? _evaluateCondition(
    String condition,
    dynamic previousOutput,
    Map<String, dynamic> outputs,
  ) {
    if (condition.isEmpty) return 'default';
    final lower = condition.toLowerCase();
    final value = previousOutput;

    if (lower == 'success' || lower == 'completed') {
      return (value is Map && value['status'] == 'success') ||
              (value != null && value.toString().contains('success'))
          ? 'success'
          : 'failure';
    }
    if (lower == 'has_result' || lower == 'non_empty') {
      return (value != null && value.toString().isNotEmpty) ? 'yes' : 'no';
    }
    // Compare against a reference value.
    final ref = condition.split(':').last.trim();
    if (value != null && value.toString() == ref) return 'match';
    if (value != null && value.toString().contains(ref)) return 'contains';
    return 'default';
  }

  // ── Helpers ───────────────────────────────────────────────────────────

  void _throwIfCancelled(WorkflowRun run) {
    if (run.cancellationRequested) {
      throw WorkflowCancelledException(run.id);
    }
  }

  bool _isStepFinished(WorkflowRun run, String stepId) {
    final stepRun = run.stepRun(stepId);
    return stepRun?.status == WorkflowStepStatus.completed ||
        stepRun?.status == WorkflowStepStatus.skipped;
  }

  Map<String, dynamic> _previousOutput(
    WorkflowDefinition definition,
    WorkflowRun run,
    WorkflowStepDefinition step,
    Map<String, dynamic> outputs,
  ) {
    final index = definition.steps.indexWhere((s) => s.id == step.id);
    if (index <= 0) return const {};
    final previous = definition.steps[index - 1];
    final value = outputs[previous.id];
    return value is Map<String, dynamic> ? value : {'value': value};
  }

  RetryPolicy _retryPolicyFor(
    WorkflowDefinition definition,
    WorkflowStepDefinition step,
  ) {
    if (step.maxRetries > 0) {
      return RetryPolicy(
        maxRetries: step.maxRetries,
        retryDelayMs: step.retryDelayMs,
      );
    }
    return RetryPolicy(
      maxRetries: definition.defaultMaxRetries,
      retryDelayMs: definition.defaultRetryDelayMs,
    );
  }
}
