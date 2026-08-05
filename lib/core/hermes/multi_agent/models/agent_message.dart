/// A message exchanged between agents via the inter-agent message bus.
///
/// Messages are the backbone of inter-agent messaging: agents publish
/// messages to a topic or direct a message to a specific agent; the bus
/// delivers them and records the conversation.
class AgentMessage {
  /// Unique message id.
  final String id;

  /// Agent id of the sender.
  final String fromAgentId;

  /// Agent id of the recipient, or null for broadcast.
  final String? toAgentId;

  /// Topic/channel the message is published on.
  final String topic;

  /// Message type (e.g. `task`, `result`, `question`, `review`).
  final String type;

  /// Message payload.
  final Map<String, dynamic> payload;

  /// Optional correlation id linking messages in a conversation.
  final String? correlationId;

  /// When the message was sent.
  final DateTime timestamp;

  AgentMessage({
    required this.id,
    required this.fromAgentId,
    this.toAgentId,
    this.topic = 'general',
    this.type = 'message',
    this.payload = const {},
    this.correlationId,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'fromAgentId': fromAgentId,
        'toAgentId': toAgentId,
        'topic': topic,
        'type': type,
        'payload': payload,
        'correlationId': correlationId,
        'timestamp': timestamp.toIso8601String(),
      }..removeWhere((_, v) => v == null);

  factory AgentMessage.fromJson(Map<String, dynamic> json) {
    return AgentMessage(
      id: json['id'] as String,
      fromAgentId: json['fromAgentId'] as String,
      toAgentId: json['toAgentId'] as String?,
      topic: json['topic'] as String? ?? 'general',
      type: json['type'] as String? ?? 'message',
      payload: json['payload'] as Map<String, dynamic>? ?? const {},
      correlationId: json['correlationId'] as String?,
      timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
