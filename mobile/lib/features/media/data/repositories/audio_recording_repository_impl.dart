import 'dart:async';
import 'dart:io';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../domain/entities/audio_recording.dart';
import '../../domain/repositories/audio_recording_repository.dart';

class AudioRecordingRepositoryImpl implements AudioRecordingRepository {
  FlutterSoundRecorder? _recorder;
  Timer? _timer;
  int _duration = 0;
  String? _currentFilePath;

  final StreamController<AudioRecording> _recordingController =
      StreamController<AudioRecording>.broadcast();

  @override
  Stream<AudioRecording> get recordingStream => _recordingController.stream;

  @override
  Future<bool> requestMicrophonePermission() async {
    try {
      final status = await Permission.microphone.request();
      return status == PermissionStatus.granted;
    } catch (e) {
      _emitState(AudioRecordingState.error);
      return false;
    }
  }

  @override
  Future<void> initializeRecorder() async {
    try {
      _emitState(AudioRecordingState.initializing);

      _recorder = FlutterSoundRecorder();
      await _recorder!.openRecorder();

      _emitState(AudioRecordingState.ready);
    } catch (e) {
      _emitState(AudioRecordingState.error);
      rethrow;
    }
  }

  @override
  Future<void> startRecording(String fileName) async {
    try {
      if (_recorder == null) {
        throw Exception('Recorder not initialized');
      }

      final directory = await getTemporaryDirectory();
      _currentFilePath = '${directory.path}/$fileName';

      await _recorder!.startRecorder(
        toFile: _currentFilePath,
        codec: Codec.aacADTS,
      );

      _duration = 0;
      _startTimer();
      _emitState(AudioRecordingState.recording);
    } catch (e) {
      _emitState(AudioRecordingState.error);
      rethrow;
    }
  }

  @override
  Future<void> stopRecording() async {
    try {
      if (_recorder == null) return;

      await _recorder!.stopRecorder();
      _stopTimer();
      _emitState(AudioRecordingState.paused);
    } catch (e) {
      _emitState(AudioRecordingState.error);
      rethrow;
    }
  }

  @override
  Future<void> pauseRecording() async {
    await stopRecording(); // Flutter Sound doesn't have native pause
  }

  @override
  Future<void> resumeRecording() async {
    if (_currentFilePath != null) {
      await startRecording(_currentFilePath!.split('/').last);
    }
  }

  @override
  Future<void> cancelRecording() async {
    try {
      _stopTimer();

      if (_recorder != null) {
        await _recorder!.stopRecorder();
      }

      if (_currentFilePath != null) {
        final file = File(_currentFilePath!);
        if (await file.exists()) {
          await file.delete();
        }
      }

      _currentFilePath = null;
      _duration = 0;
      _emitState(AudioRecordingState.ready);
    } catch (e) {
      _emitState(AudioRecordingState.error);
      rethrow;
    }
  }

  @override
  Future<File?> saveRecording(String filePath) async {
    try {
      if (_currentFilePath == null) return null;

      final file = File(_currentFilePath!);
      if (await file.exists()) {
        _emitState(AudioRecordingState.stopped);
        return file;
      }
      return null;
    } catch (e) {
      _emitState(AudioRecordingState.error);
      return null;
    }
  }

  @override
  Future<void> dispose() async {
    _stopTimer();
    _recordingController.close();

    if (_recorder != null) {
      await _recorder!.closeRecorder();
      _recorder = null;
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _duration++;
      _emitCurrentState();
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  void _emitState(AudioRecordingState state) {
    final recording = AudioRecording(
      filePath: _currentFilePath,
      duration: _duration,
      state: state,
      createdAt: DateTime.now(),
    );
    _recordingController.add(recording);
  }

  void _emitCurrentState() {
    final currentState =
        _recorder?.isRecording == true
            ? AudioRecordingState.recording
            : AudioRecordingState.paused;
    _emitState(currentState);
  }
}
