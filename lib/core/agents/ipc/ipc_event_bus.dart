import 'dart:async';

class IPCEvent {
  final String id;
  final String senderId;
  final String targetId;
  final String eventType;
  final Map<String, dynamic> payload;
  final DateTime timestamp;

  IPCEvent({
    required this.id,
    required this.senderId,
    required this.targetId,
    required this.eventType,
    this.payload = const {},
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toJson() => {
    'id': id,
    'senderId': senderId,
    'targetId': targetId,
    'eventType': eventType,
    'payload': payload,
    'timestamp': timestamp.toIso8601String(),
  };
}

class IPCEventBus {
  final _controller = StreamController<IPCEvent>.broadcast();

  /// Stream of all IPC events
  Stream<IPCEvent> get stream => _controller.stream;

  /// Stream filtered by target subagent ID
  Stream<IPCEvent> listenForTarget(String targetId) {
    return _controller.stream.where((event) => event.targetId == targetId || event.targetId == '*');
  }

  /// Stream filtered by event type
  Stream<IPCEvent> listenForType(String eventType) {
    return _controller.stream.where((event) => event.eventType == eventType);
  }

  /// Publish event to bus
  void publish(IPCEvent event) {
    if (!_controller.isClosed) {
      _controller.add(event);
    }
  }

  /// Dispose event bus stream safely
  Future<void> dispose() async {
    await _controller.close();
  }
}
