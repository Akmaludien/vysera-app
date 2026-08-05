class PromptTemplate {
  final String id;
  final String name;
  final String category;
  final String systemPrompt;
  final String userPromptTemplate;

  const PromptTemplate({
    required this.id,
    required this.name,
    required this.category,
    required this.systemPrompt,
    required this.userPromptTemplate,
  });

  String formatUserPrompt(Map<String, String> variables) {
    String formatted = userPromptTemplate;
    variables.forEach((key, value) {
      formatted = formatted.replaceAll('{$key}', value);
    });
    return formatted;
  }
}

class PromptTemplatesEngine {
  final List<PromptTemplate> _builtInTemplates = const [
    PromptTemplate(
      id: 'template_summarize',
      name: 'Summarize Note',
      category: 'Productivity',
      systemPrompt: 'You are a concise executive assistant. Summarize the text into key bullet points.',
      userPromptTemplate: 'Please summarize the following note content:\n\n{content}',
    ),
    PromptTemplate(
      id: 'template_extract_tasks',
      name: 'Extract Action Items',
      category: 'Tasks',
      systemPrompt: 'You are a task extractor. Extract all actionable task items from the text.',
      userPromptTemplate: 'Extract all tasks from the text below:\n\n{content}',
    ),
    PromptTemplate(
      id: 'template_code_review',
      name: 'Code Review & Refactor',
      category: 'Engineering',
      systemPrompt: 'You are a senior software architect. Analyze the code for bugs and architectural improvements.',
      userPromptTemplate: 'Review the following code snippet:\n\n```\n{code}\n```',
    ),
  ];

  List<PromptTemplate> getTemplates() => _builtInTemplates;

  PromptTemplate? getTemplateById(String id) {
    try {
      return _builtInTemplates.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }
}
