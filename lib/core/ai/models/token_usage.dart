class TokenUsage {
  final int promptTokens;
  final int completionTokens;
  final int totalTokens;
  final double estimatedCost;

  const TokenUsage({
    this.promptTokens = 0,
    this.completionTokens = 0,
    this.totalTokens = 0,
    this.estimatedCost = 0.0,
  });

  factory TokenUsage.calculate({
    required int promptTokens,
    required int completionTokens,
    double promptPricePerK = 0.0015,
    double completionPricePerK = 0.002,
  }) {
    final total = promptTokens + completionTokens;
    final cost = (promptTokens / 1000.0 * promptPricePerK) +
        (completionTokens / 1000.0 * completionPricePerK);
    return TokenUsage(
      promptTokens: promptTokens,
      completionTokens: completionTokens,
      totalTokens: total,
      estimatedCost: cost,
    );
  }

  TokenUsage operator +(TokenUsage other) {
    return TokenUsage(
      promptTokens: promptTokens + other.promptTokens,
      completionTokens: completionTokens + other.completionTokens,
      totalTokens: totalTokens + other.totalTokens,
      estimatedCost: estimatedCost + other.estimatedCost,
    );
  }

  Map<String, dynamic> toJson() => {
        'promptTokens': promptTokens,
        'completionTokens': completionTokens,
        'totalTokens': totalTokens,
        'estimatedCost': estimatedCost,
      };

  factory TokenUsage.fromJson(Map<String, dynamic> json) => TokenUsage(
        promptTokens: json['promptTokens'] as int? ?? 0,
        completionTokens: json['completionTokens'] as int? ?? 0,
        totalTokens: json['totalTokens'] as int? ?? 0,
        estimatedCost: (json['estimatedCost'] as num?)?.toDouble() ?? 0.0,
      );
}
