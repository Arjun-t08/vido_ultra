enum VideoEventType {
  initializing,
  ready,
  bufferStart,
  bufferEnd,
  completed,
  playPercentage,
  error,
}

class VideoEvent {
  final VideoEventType type;
  final dynamic data;
  final DateTime timestamp;

  VideoEvent({required this.type, this.data}) : timestamp = DateTime.now();

  @override
  String toString() =>
      'VideoEvent(type: $type, data: $data, timestamp: $timestamp)';
}
