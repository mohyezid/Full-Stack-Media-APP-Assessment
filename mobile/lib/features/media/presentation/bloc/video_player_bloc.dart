// ignore_for_file: invalid_use_of_visible_for_testing_member

import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:video_player/video_player.dart';
import '../../domain/entities/media_file.dart';
import '../../../../core/constants/app_constants.dart';

// Events
abstract class VideoPlayerEvent extends Equatable {
  const VideoPlayerEvent();

  @override
  List<Object?> get props => [];
}

class LoadVideo extends VideoPlayerEvent {
  final MediaFile mediaFile;

  const LoadVideo(this.mediaFile);

  @override
  List<Object?> get props => [mediaFile];
}

class PlayVideo extends VideoPlayerEvent {
  const PlayVideo();
}

class PauseVideo extends VideoPlayerEvent {
  const PauseVideo();
}

class StopVideo extends VideoPlayerEvent {
  const StopVideo();
}

class SeekVideo extends VideoPlayerEvent {
  final Duration position;

  const SeekVideo(this.position);

  @override
  List<Object?> get props => [position];
}

class UpdateVideoProgress extends VideoPlayerEvent {
  final Duration position;
  final Duration duration;

  const UpdateVideoProgress({required this.position, required this.duration});

  @override
  List<Object?> get props => [position, duration];
}

class ResetVideoPlayer extends VideoPlayerEvent {
  const ResetVideoPlayer();
}

// States
abstract class VideoPlayerState extends Equatable {
  const VideoPlayerState();

  @override
  List<Object?> get props => [];
}

class VideoPlayerInitial extends VideoPlayerState {
  const VideoPlayerInitial();
}

class VideoPlayerLoading extends VideoPlayerState {
  const VideoPlayerLoading();
}

class VideoPlayerLoaded extends VideoPlayerState {
  final MediaFile mediaFile;
  final bool isPlaying;
  final bool isLoading;
  final Duration position;
  final Duration duration;
  final String? errorMessage;
  final VideoPlayerController? controller;

  const VideoPlayerLoaded({
    required this.mediaFile,
    this.isPlaying = false,
    this.isLoading = false,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.errorMessage,
    this.controller,
  });

  @override
  List<Object?> get props => [
    mediaFile,
    isPlaying,
    isLoading,
    position,
    duration,
    errorMessage,
    controller,
  ];

  VideoPlayerLoaded copyWith({
    MediaFile? mediaFile,
    bool? isPlaying,
    bool? isLoading,
    Duration? position,
    Duration? duration,
    String? errorMessage,
    VideoPlayerController? controller,
  }) {
    return VideoPlayerLoaded(
      mediaFile: mediaFile ?? this.mediaFile,
      isPlaying: isPlaying ?? this.isPlaying,
      isLoading: isLoading ?? this.isLoading,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      errorMessage: errorMessage ?? this.errorMessage,
      controller: controller ?? this.controller,
    );
  }
}

class VideoPlayerError extends VideoPlayerState {
  final String message;

  const VideoPlayerError(this.message);

  @override
  List<Object?> get props => [message];
}

// Bloc
class VideoPlayerBloc extends Bloc<VideoPlayerEvent, VideoPlayerState> {
  VideoPlayerController? _videoPlayerController;
  StreamSubscription? _playerStateSubscription;
  StreamSubscription? _positionSubscription;
  StreamSubscription? _durationSubscription;

  // Performance optimization: Debounce timer for position updates
  Timer? _positionDebounceTimer;
  Duration _lastPosition = Duration.zero;
  Duration _lastDuration = Duration.zero;

  VideoPlayerBloc() : super(const VideoPlayerInitial()) {
    on<LoadVideo>(_onLoadVideo);
    on<PlayVideo>(_onPlayVideo);
    on<PauseVideo>(_onPauseVideo);
    on<StopVideo>(_onStopVideo);
    on<SeekVideo>(_onSeekVideo);
    on<UpdateVideoProgress>(_onUpdateVideoProgress);
    on<ResetVideoPlayer>(_onResetVideoPlayer);
  }

  Future<void> _onLoadVideo(
    LoadVideo event,
    Emitter<VideoPlayerState> emit,
  ) async {
    try {
      emit(const VideoPlayerLoading());

      final videoUrl = _getVideoUrl(event.mediaFile);

      // Initialize video player
      _videoPlayerController = VideoPlayerController.networkUrl(
        Uri.parse(videoUrl),
      );

      await _videoPlayerController!.initialize();

      // Setup listeners
      _setupPlayerListeners();

      emit(
        VideoPlayerLoaded(
          mediaFile: event.mediaFile,
          isPlaying: false,
          isLoading: false,
          position: Duration.zero,
          duration: _videoPlayerController!.value.duration,
          controller: _videoPlayerController,
        ),
      );
    } catch (e) {
      emit(VideoPlayerError('Failed to load video: $e'));
    }
  }

  void _setupPlayerListeners() {
    // Listen to player state changes
    _videoPlayerController!.addListener(() {
      if (state is VideoPlayerLoaded) {
        final currentState = state as VideoPlayerLoaded;
        final isPlaying = _videoPlayerController!.value.isPlaying;
        final isLoading = _videoPlayerController!.value.isInitialized == false;
        final position = _videoPlayerController!.value.position;
        final duration = _videoPlayerController!.value.duration;

        // Check if video has finished playing
        if (isPlaying && position >= duration && duration > Duration.zero) {
          // Video finished, pause and reset to beginning
          _videoPlayerController?.pause();
          _videoPlayerController?.seekTo(Duration.zero);
          add(UpdateVideoProgress(position: Duration.zero, duration: duration));
          // Emit paused state
          emit(
            currentState.copyWith(isPlaying: false, position: Duration.zero),
          );
        } else {
          // Only emit if state actually changed
          if (currentState.isPlaying != isPlaying ||
              currentState.isLoading != isLoading) {
            emit(
              currentState.copyWith(isPlaying: isPlaying, isLoading: isLoading),
            );
          }
        }
      }
    });

    // Performance optimization: Debounced position updates
    _positionSubscription = Stream.periodic(
      const Duration(milliseconds: 500),
      (_) => _videoPlayerController!.value.position,
    ).listen((position) {
      if (state is VideoPlayerLoaded) {
        final currentState = state as VideoPlayerLoaded;

        // Only update if position changed significantly (> 1 second)
        if ((position - _lastPosition).abs() > const Duration(seconds: 1)) {
          _lastPosition = position;
          add(
            UpdateVideoProgress(
              position: position,
              duration: currentState.duration,
            ),
          );
        }
      }
    });

    // Listen to duration changes
    _durationSubscription = Stream.periodic(
      const Duration(seconds: 1),
      (_) => _videoPlayerController!.value.duration,
    ).listen((duration) {
      if (state is VideoPlayerLoaded && duration != Duration.zero) {
        final currentState = state as VideoPlayerLoaded;

        // Only update if duration changed
        if (duration != _lastDuration) {
          _lastDuration = duration;
          add(
            UpdateVideoProgress(
              position: currentState.position,
              duration: duration,
            ),
          );
        }
      }
    });
  }

  Future<void> _onPlayVideo(
    PlayVideo event,
    Emitter<VideoPlayerState> emit,
  ) async {
    try {
      if (state is VideoPlayerLoaded) {
        final currentState = state as VideoPlayerLoaded;
        await _videoPlayerController?.play();
        emit(currentState.copyWith(isPlaying: true));
      }
    } catch (e) {
      if (state is VideoPlayerLoaded) {
        final currentState = state as VideoPlayerLoaded;
        emit(currentState.copyWith(errorMessage: 'Failed to play video: $e'));
      }
    }
  }

  Future<void> _onPauseVideo(
    PauseVideo event,
    Emitter<VideoPlayerState> emit,
  ) async {
    try {
      if (state is VideoPlayerLoaded) {
        final currentState = state as VideoPlayerLoaded;
        await _videoPlayerController?.pause();
        emit(currentState.copyWith(isPlaying: false));
      }
    } catch (e) {
      if (state is VideoPlayerLoaded) {
        final currentState = state as VideoPlayerLoaded;
        emit(currentState.copyWith(errorMessage: 'Failed to pause video: $e'));
      }
    }
  }

  Future<void> _onStopVideo(
    StopVideo event,
    Emitter<VideoPlayerState> emit,
  ) async {
    try {
      if (state is VideoPlayerLoaded) {
        final currentState = state as VideoPlayerLoaded;
        await _videoPlayerController?.pause();
        await _videoPlayerController?.seekTo(Duration.zero);
        emit(currentState.copyWith(isPlaying: false, position: Duration.zero));
      }
    } catch (e) {
      if (state is VideoPlayerLoaded) {
        final currentState = state as VideoPlayerLoaded;
        emit(currentState.copyWith(errorMessage: 'Failed to stop video: $e'));
      }
    }
  }

  void _onSeekVideo(SeekVideo event, Emitter<VideoPlayerState> emit) {
    try {
      if (state is VideoPlayerLoaded) {
        _videoPlayerController?.seekTo(event.position);
      }
    } catch (e) {
      if (state is VideoPlayerLoaded) {
        final currentState = state as VideoPlayerLoaded;
        emit(currentState.copyWith(errorMessage: 'Failed to seek video: $e'));
      }
    }
  }

  void _onUpdateVideoProgress(
    UpdateVideoProgress event,
    Emitter<VideoPlayerState> emit,
  ) {
    if (state is VideoPlayerLoaded) {
      final currentState = state as VideoPlayerLoaded;
      emit(
        currentState.copyWith(
          position: event.position,
          duration: event.duration,
        ),
      );
    }
  }

  void _onResetVideoPlayer(
    ResetVideoPlayer event,
    Emitter<VideoPlayerState> emit,
  ) {
    // Clean up resources
    _positionDebounceTimer?.cancel();
    _playerStateSubscription?.cancel();
    _positionSubscription?.cancel();
    _durationSubscription?.cancel();

    // Only dispose if controller exists and hasn't been disposed
    if (_videoPlayerController != null) {
      try {
        _videoPlayerController!.dispose();
      } catch (e) {
        // Controller might already be disposed, ignore error
      }
      _videoPlayerController = null;
    }

    _lastPosition = Duration.zero;
    _lastDuration = Duration.zero;
    emit(const VideoPlayerInitial());
  }

  String _getVideoUrl(MediaFile mediaFile) {
    String videoUrl;

    if (mediaFile.fileUrl.isNotEmpty) {
      videoUrl = mediaFile.fileUrl;
    } else {
      // Construct URL from base URL and file name
      videoUrl = '${AppConstants.mediaBaseUrl}/media/${mediaFile.fileName}';
    }

    // Ensure the URL is properly formatted
    if (!videoUrl.startsWith('http://') && !videoUrl.startsWith('https://')) {
      videoUrl = 'http://$videoUrl';
    }

    return videoUrl;
  }

  @override
  Future<void> close() {
    // Performance optimization: Ensure all resources are cleaned up
    _positionDebounceTimer?.cancel();
    _playerStateSubscription?.cancel();
    _positionSubscription?.cancel();
    _durationSubscription?.cancel();

    // Only dispose if controller exists and hasn't been disposed
    if (_videoPlayerController != null) {
      try {
        _videoPlayerController!.dispose();
      } catch (e) {
        // Controller might already be disposed, ignore error
      }
      _videoPlayerController = null;
    }

    return super.close();
  }
}
