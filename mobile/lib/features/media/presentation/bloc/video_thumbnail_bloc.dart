import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/media_file.dart';
import '../../domain/services/video_thumbnail_service.dart';
import '../../../../core/constants/app_constants.dart';

// Events
abstract class VideoThumbnailEvent extends Equatable {
  const VideoThumbnailEvent();

  @override
  List<Object?> get props => [];
}

class GenerateThumbnail extends VideoThumbnailEvent {
  final MediaFile mediaFile;

  const GenerateThumbnail(this.mediaFile);

  @override
  List<Object?> get props => [mediaFile];
}

class ClearThumbnailCache extends VideoThumbnailEvent {
  const ClearThumbnailCache();
}

// States
abstract class VideoThumbnailState extends Equatable {
  const VideoThumbnailState();

  @override
  List<Object?> get props => [];
}

class VideoThumbnailInitial extends VideoThumbnailState {
  const VideoThumbnailInitial();
}

class VideoThumbnailLoading extends VideoThumbnailState {
  const VideoThumbnailLoading();
}

class VideoThumbnailLoaded extends VideoThumbnailState {
  final String thumbnailPath;
  final MediaFile mediaFile;

  const VideoThumbnailLoaded({
    required this.thumbnailPath,
    required this.mediaFile,
  });

  @override
  List<Object?> get props => [thumbnailPath, mediaFile];
}

class VideoThumbnailError extends VideoThumbnailState {
  final String message;
  final MediaFile mediaFile;

  const VideoThumbnailError({required this.message, required this.mediaFile});

  @override
  List<Object?> get props => [message, mediaFile];
}

// Bloc
class VideoThumbnailBloc
    extends Bloc<VideoThumbnailEvent, VideoThumbnailState> {
  VideoThumbnailBloc() : super(const VideoThumbnailInitial()) {
    on<GenerateThumbnail>(_onGenerateThumbnail);
    on<ClearThumbnailCache>(_onClearThumbnailCache);
  }

  Future<void> _onGenerateThumbnail(
    GenerateThumbnail event,
    Emitter<VideoThumbnailState> emit,
  ) async {
    try {
      emit(const VideoThumbnailLoading());

      final videoUrl = _getVideoUrl(event.mediaFile);
      final thumbnailPath =
          await VideoThumbnailService.generateNetworkThumbnail(videoUrl);

      if (thumbnailPath != null) {
        emit(
          VideoThumbnailLoaded(
            thumbnailPath: thumbnailPath,
            mediaFile: event.mediaFile,
          ),
        );
      } else {
        emit(
          VideoThumbnailError(
            message: 'Failed to generate thumbnail',
            mediaFile: event.mediaFile,
          ),
        );
      }
    } catch (e) {
      emit(
        VideoThumbnailError(
          message: 'Error generating thumbnail: $e',
          mediaFile: event.mediaFile,
        ),
      );
    }
  }

  void _onClearThumbnailCache(
    ClearThumbnailCache event,
    Emitter<VideoThumbnailState> emit,
  ) {
    VideoThumbnailService.clearCache();
    emit(const VideoThumbnailInitial());
  }

  String _getVideoUrl(MediaFile mediaFile) {
    if (mediaFile.fileUrl.isNotEmpty) {
      return mediaFile.fileUrl;
    } else {
      // Construct URL from base URL and file name
      return '${AppConstants.mediaBaseUrl}/media/${mediaFile.fileName}';
    }
  }
}
