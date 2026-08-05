class AIRequest {
  final String prompt;
  final String? systemPrompt;
  final double? temperature;
  final int? maxTokens;
  final bool stream;
  final String? conversationId;
  final List<String> attachments;
  final Map<String, dynamic> metadata;

  const AIRequest({
    required this.prompt,
    this.systemPrompt,
    this.temperature,
    this.maxTokens,
    this.stream = false,
    this.conversationId,
    this.attachments = const [],
    this.metadata = const {},
  });

  AIRequest copyWith({
    String? prompt,
    String? systemPrompt,
    double? temperature,
    int? maxTokens,
    bool? stream,
    String? conversationId,
    List<String>? attachments,
    Map<String, dynamic>? metadata,
  }) {
    return AIRequest(
      prompt: prompt ?? this.prompt,
      systemPrompt: systemPrompt ?? this.systemPrompt,
      temperature: temperature ?? this.temperature,
      maxTokens: maxTokens ?? this.maxTokens,
      stream: stream ?? this.stream,
      conversationId: conversationId ?? this.conversationId,
      attachments: attachments ?? this.attachments,
      metadata: metadata ?? this.metadata,
    );
  }

  Map<String, dynamic> toJson() => {
        'prompt': prompt,
        'systemPrompt': systemPrompt,
        'temperature': temperature,
        'maxTokens': maxTokens,
        'stream': stream,
        'conversationId': conversationId,
        'attachments': attachments,
        'metadata': metadata,
      };

  factory AIRequest.fromJson(Map<String, dynamic> json) => AIRequest(
        prompt: json['prompt'] as String? ?? '',
        systemPrompt: json['systemPrompt'] as String?,
        temperature: (json['temperature'] as num?)?.toDouble(),
        maxTokens: json['maxTokens'] as int?,
        stream: json['stream'] as bool? ?? false,
        conversationId: json['conversationId'] as String?,
        attachments: (json['attachments'] as List<dynamic>?)?.map((e) => e as String).toList() ?? const [],
        metadata: (json['metadata'] as Map<String, dynamic>?) ?? const {},
      );
}
