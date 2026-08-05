import 'dart:async';

import '../models/agent_message.dart';
import '../registry/agent_registry.dart';

/// Inter-agent message bus.
///
/// The bus is the messaging backbone of the multi-agent system:
///   * agents publish messages to a topic (broadcast) or direct to a recipient,
///   * messages are delivered to subscribed listeners and (optionally) to the
///     target agent's `handleMessage`,
///   * all messages are recorded in an in-memory log for audit / shared
///     context history.
class AgentMessageBus {
  final AgentRegistry registry;
  final StreamController<AgentMessage> _messages =
      StreamController<AgentMessage>.broadcast();
  final List<AgentMessage> _log = [];

  AgentMessageBus(this.registry);

  /// All messages sent (audit log, newest first).
  List<AgentMessage> get messageLog =>
      List.unmodifiable(_log.reversed);

  /// Stream of all messages flowing through the bus.
  Stream<AgentMessage> get messages => _messages.stream;

  /// Sends [message], records it, and delivers it.
  Future<void> publish(AgentMessage message) async {
    _log.add(message);
    _messages.add(message);

    // Direct delivery to the target agent if it is registered.
    if (message.toAgentId != null && registry.contains(message.toAgentId!)) {
      final target = registry.require(message.toAgentId!);
      await target.handleMessage(message);
    }
  }

  /// Convenience: sends a direct message from [from] to [to].
  Future<void> send({
    required String from,
    required String to,
    required String type,
    Map<String, dynamic> payload = const {},
    String? correlationId,
    String topic = 'direct',
  }) {
    return publish(
      AgentMessage(
        id: 'msg_${DateTime.now().microsecondsSinceEpoch}',
        fromAgentId: from,
        toAgentId: to,
        type: type,
        payload: payload,
        correlationId: correlationId,
        topic: topic,
      ),
    );
  }

  /// Broadcasts a message to a topic (no specific recipient).
  Future<void> broadcast({
    required String from,
    required String type,
    Map<String, dynamic> payload = const {},
    String topic = 'general',
    String? correlationId,
  }) {
    return publish(
      AgentMessage(
        id: 'msg_${DateTime.now().microsecondsSinceEpoch}',
        fromAgentId: from,
        type: type,
        payload: payload,
        correlationId: correlationId,
        topic: topic,
      ),
    );
  }

  /// Messages matching [correlationId] (a collaboration's conversation).
  List<AgentMessage> messagesFor(String correlationId) =>
      _log.where((m) => m.correlationId == correlationId).toList();

  Future<void> dispose() async {
    await _messages.close();
  }
}
