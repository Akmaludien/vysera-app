import 'package:flutter_test/flutter_test.dart';
import 'package:vysera/core/domain/entities/space_entity.dart';
import 'package:vysera/core/domain/entities/note_entity.dart';
import 'package:vysera/core/services/ai/prompt_templates_engine.dart';
import 'package:vysera/core/services/ai/context_injector.dart';

void main() {
  group('Phase 35-38 Streaming & Prompt Engine Unit Tests', () {
    final templateEngine = PromptTemplatesEngine();
    final contextInjector = ContextInjector();
    final now = DateTime.now();

    test('PromptTemplatesEngine returns built-in templates and formats variables', () {
      final templates = templateEngine.getTemplates();
      expect(templates.isNotEmpty, equals(true));

      final summarizeTemplate = templateEngine.getTemplateById('template_summarize');
      expect(summarizeTemplate, isNotNull);

      final formatted = summarizeTemplate!.formatUserPrompt({'content': 'Antigravity Architecture Spec'});
      expect(formatted.contains('Antigravity Architecture Spec'), equals(true));
    });

    test('ContextInjector formats active space and notes into system prompt context', () {
      final testSpace = SpaceEntity(
        id: 'spc_1',
        name: 'AI Engineering Space',
        category: SpaceCategory.work,
        createdAt: now,
        updatedAt: now,
      );

      final testNote = NoteEntity(
        id: 'n1',
        title: 'System Prompt Blueprint',
        content: 'Drafting LLM prompts',
        createdAt: now,
        updatedAt: now,
      );

      final contextStr = contextInjector.injectWorkspaceContext(
        activeSpace: testSpace,
        recentNotes: [testNote],
      );

      expect(contextStr.contains('AI Engineering Space'), equals(true));
      expect(contextStr.contains('System Prompt Blueprint'), equals(true));
    });
  });
}
