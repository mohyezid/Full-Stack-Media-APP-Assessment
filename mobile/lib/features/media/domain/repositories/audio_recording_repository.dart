import 'dart:io';
import '../entities/audio_recording.dart';

abstract class AudioRecordingRepository {
  Future<bool> requestMicrophonePermission();
  Future<void> initializeRecorder();
  Future<void> startRecording(String filePath);
  Future<void> stopRecording();
  Future<void> pauseRecording();
  Future<void> resumeRecording();
  Future<void> cancelRecording();
  Future<File?> saveRecording(String filePath);
  Future<void> dispose();
  Stream<AudioRecording> get recordingStream;
}
