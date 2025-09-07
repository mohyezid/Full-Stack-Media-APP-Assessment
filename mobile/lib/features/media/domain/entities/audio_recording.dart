class AudioRecording {
  final String? filePath;
  final int duration;
  final AudioRecordingState state;
  final DateTime? createdAt;

  const AudioRecording({
    this.filePath,
    required this.duration,
    required this.state,
    this.createdAt,
  });

  AudioRecording copyWith({
    String? filePath,
    int? duration,
    AudioRecordingState? state,
    DateTime? createdAt,
  }) {
    return AudioRecording(
      filePath: filePath ?? this.filePath,
      duration: duration ?? this.duration,
      state: state ?? this.state,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

enum AudioRecordingState {
  initial,
  initializing,
  ready,
  recording,
  paused,
  stopped,
  error,
}
