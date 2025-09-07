import 'dart:io';
import '../entities/audio_recording.dart';
import '../repositories/audio_recording_repository.dart';

class AudioRecordingUseCases {
  final AudioRecordingRepository _repository;

  AudioRecordingUseCases(this._repository);

  Stream<AudioRecording> get recordingStream => _repository.recordingStream;

  Future<bool> requestPermission() async {
    return await _repository.requestMicrophonePermission();
  }

  Future<void> initialize() async {
    await _repository.initializeRecorder();
  }

  Future<void> startRecording() async {
    final filePath = await _generateFilePath();
    await _repository.startRecording(filePath);
  }

  Future<void> stopRecording() async {
    await _repository.stopRecording();
  }

  Future<void> pauseRecording() async {
    await _repository.pauseRecording();
  }

  Future<void> resumeRecording() async {
    await _repository.resumeRecording();
  }

  Future<void> cancelRecording() async {
    await _repository.cancelRecording();
  }

  Future<File?> saveRecording(String filePath) async {
    return await _repository.saveRecording(filePath);
  }

  Future<void> dispose() async {
    await _repository.dispose();
  }

  Future<String> _generateFilePath() async {
    // This will be implemented in the repository layer
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return 'audio_$timestamp.aac';
  }
}
