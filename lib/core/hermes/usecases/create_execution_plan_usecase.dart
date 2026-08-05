import '../../ai/models/ai_provider.dart';
import '../models/execution_plan.dart';
import '../planner/hermes_planner.dart';

class CreateExecutionPlanUseCase {
  final HermesPlanner planner;

  CreateExecutionPlanUseCase(this.planner);

  ExecutionPlan execute({
    required String prompt,
    AIProvider preferredProvider = AIProvider.openai,
    String preferredModel = 'gpt-4o',
  }) {
    return planner.createPlan(
      prompt: prompt,
      preferredProvider: preferredProvider,
      preferredModel: preferredModel,
    );
  }
}
