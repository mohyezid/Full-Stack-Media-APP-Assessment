import 'dart:async';
import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/audio_recording.dart';
import '../../domain/usecases/audio_recording_use_cases.dart';

// Events
abstract class AudioRecordingEvent {}

class AudioRecordingInitialize extends AudioRecordingEvent {}

class AudioRecordingStart extends AudioRecordingEvent {}

class AudioRecordingStop extends AudioRecordingEvent {}

class AudioRecordingResume extends AudioRecordingEvent {}

class AudioRecordingCancel extends AudioRecordingEvent {}

class AudioRecordingSave extends AudioRecordingEvent {}

class AudioRecordingStateChanged extends AudioRecordingEvent {
  final AudioRecording recording;

  AudioRecordingStateChanged(this.recording);
}

// States
abstract class AudioRecordingBlocState {}

class AudioRecordingInitial extends AudioRecordingBlocState {}

class AudioRecordingLoading extends AudioRecordingBlocState {}

class AudioRecordingReady extends AudioRecordingBlocState {
  final AudioRecording recording;

  AudioRecordingReady(this.recording);
}

class AudioRecordingInProgress extends AudioRecordingBlocState {
  final AudioRecording recording;

  AudioRecordingInProgress(this.recording);
}

class AudioRecordingPaused extends AudioRecordingBlocState {
  final AudioRecording recording;

  AudioRecordingPaused(this.recording);
}

class AudioRecordingCompleted extends AudioRecordingBlocState {
  final File audioFile;

  AudioRecordingCompleted(this.audioFile);
}

class AudioRecordingError extends AudioRecordingBlocState {
  final String message;

  AudioRecordingError(this.message);
}

class AudioRecordingCancelled extends AudioRecordingBlocState {}

// BLoC
class AudioRecordingBloc
    extends Bloc<AudioRecordingEvent, AudioRecordingBlocState> {
  final AudioRecordingUseCases _useCases;
  StreamSubscription<AudioRecording>? _recordingSubscription;

  AudioRecordingBloc(this._useCases) : super(AudioRecordingInitial()) {
    on<AudioRecordingInitialize>(_onInitialize);
    on<AudioRecordingStart>(_onStart);
    on<AudioRecordingStop>(_onStop);
    on<AudioRecordingResume>(_onResume);
    on<AudioRecordingCancel>(_onCancel);
    on<AudioRecordingSave>(_onSave);
    on<AudioRecordingStateChanged>(_onStateChanged);

    // Listen to recording stream
    _recordingSubscription = _useCases.recordingStream.listen(
      (recording) => add(AudioRecordingStateChanged(recording)),
    );
  }

  Future<void> _onInitialize(
    AudioRecordingInitialize event,
    Emitter<AudioRecordingBlocState> emit,
  ) async {
    try {
      emit(AudioRecordingLoading());

      final hasPermission = await _useCases.requestPermission();
      if (!hasPermission) {
        emit(AudioRecordingError('Microphone permission is required'));
        return;
      }

      await _useCases.initialize();
    } catch (e) {
      emit(AudioRecordingError('Failed to initialize recorder: $e'));
    }
  }

  Future<void> _onStart(
    AudioRecordingStart event,
    Emitter<AudioRecordingBlocState> emit,
  ) async {
    try {
      await _useCases.startRecording();
    } catch (e) {
      emit(AudioRecordingError('Failed to start recording: $e'));
    }
  }

  Future<void> _onStop(
    AudioRecordingStop event,
    Emitter<AudioRecordingBlocState> emit,
  ) async {
    try {
      await _useCases.stopRecording();
    } catch (e) {
      emit(AudioRecordingError('Failed to stop recording: $e'));
    }
  }

  Future<void> _onResume(
    AudioRecordingResume event,
    Emitter<AudioRecordingBlocState> emit,
  ) async {
    try {
      await _useCases.resumeRecording();
    } catch (e) {
      emit(AudioRecordingError('Failed to resume recording: $e'));
    }
  }

  Future<void> _onCancel(
    AudioRecordingCancel event,
    Emitter<AudioRecordingBlocState> emit,
  ) async {
    try {
      await _useCases.cancelRecording();
      emit(AudioRecordingCancelled());
    } catch (e) {
      emit(AudioRecordingError('Failed to cancel recording: $e'));
    }
  }

  Future<void> _onSave(
    AudioRecordingSave event,
    Emitter<AudioRecordingBlocState> emit,
  ) async {
    try {
      if (state is AudioRecordingPaused) {
        final pausedState = state as AudioRecordingPaused;
        final filePath = pausedState.recording.filePath;

        if (filePath != null) {
          final file = await _useCases.saveRecording(filePath);
          if (file != null) {
            emit(AudioRecordingCompleted(file));
          } else {
            emit(AudioRecordingError('Failed to save recording'));
          }
        }
      }
    } catch (e) {
      emit(AudioRecordingError('Failed to save recording: $e'));
    }
  }

  void _onStateChanged(
    AudioRecordingStateChanged event,
    Emitter<AudioRecordingBlocState> emit,
  ) {
    final recording = event.recording;

    switch (recording.state) {
      case AudioRecordingState.ready:
        emit(AudioRecordingReady(recording));
        break;
      case AudioRecordingState.recording:
        emit(AudioRecordingInProgress(recording));
        break;
      case AudioRecordingState.paused:
      case AudioRecordingState.stopped:
        emit(AudioRecordingPaused(recording));
        break;
      case AudioRecordingState.error:
        emit(AudioRecordingError('Recording error occurred'));
        break;
      default:
        break;
    }
  }

  @override
  Future<void> close() {
    _recordingSubscription?.cancel();
    _useCases.dispose();
    return super.close();
  }
}
