import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import '../../domain/entities/media_file.dart';
import '../../domain/usecases/media_use_cases.dart';

// Events
abstract class MediaEvent extends Equatable {
  const MediaEvent();

  @override
  List<Object?> get props => [];
}

class LoadMediaFiles extends MediaEvent {
  final String? search;
  final String? filter;
  final int? page;

  const LoadMediaFiles({this.search, this.filter, this.page});

  @override
  List<Object?> get props => [search, filter, page];
}

class UploadMediaFile extends MediaEvent {
  final File file;
  final String fileName;
  final String fileType;

  const UploadMediaFile({
    required this.file,
    required this.fileName,
    required this.fileType,
  });

  @override
  List<Object?> get props => [file, fileName, fileType];
}

class DeleteMediaFile extends MediaEvent {
  final String fileId;

  const DeleteMediaFile(this.fileId);

  @override
  List<Object?> get props => [fileId];
}

// States
abstract class MediaState extends Equatable {
  const MediaState();

  @override
  List<Object?> get props => [];
}

class MediaInitial extends MediaState {}

class MediaLoading extends MediaState {}

class MediaLoaded extends MediaState {
  final List<MediaFile> mediaFiles;

  const MediaLoaded(this.mediaFiles);

  @override
  List<Object?> get props => [mediaFiles];
}

class MediaUploading extends MediaState {
  final File file;
  final String fileName;
  final double progress;

  const MediaUploading({
    required this.file,
    required this.fileName,
    this.progress = 0.0,
  });

  @override
  List<Object?> get props => [file, fileName, progress];
}

class MediaUploadSuccess extends MediaState {
  final MediaFile uploadedFile;
  final List<MediaFile> mediaFiles;

  const MediaUploadSuccess({
    required this.uploadedFile,
    required this.mediaFiles,
  });

  @override
  List<Object?> get props => [uploadedFile, mediaFiles];
}

class MediaError extends MediaState {
  final String message;

  const MediaError(this.message);

  @override
  List<Object?> get props => [message];
}

class MediaAuthenticationError extends MediaState {
  final String message;

  const MediaAuthenticationError(this.message);

  @override
  List<Object?> get props => [message];
}

// BLoC
class MediaBloc extends Bloc<MediaEvent, MediaState> {
  final MediaUseCases useCases;

  MediaBloc({required this.useCases}) : super(MediaInitial()) {
    on<LoadMediaFiles>(_onLoadMediaFiles);
    on<UploadMediaFile>(_onUploadMediaFile);
    on<DeleteMediaFile>(_onDeleteMediaFile);
  }

  Future<void> _onLoadMediaFiles(
    LoadMediaFiles event,
    Emitter<MediaState> emit,
  ) async {
    emit(MediaLoading());

    final result = await useCases.getMediaFiles(
      search: event.search,
      filter: event.filter,
      page: event.page,
    );

    result.fold(
      (failure) {
        // Check if it's an authentication error
        if (failure.message.toLowerCase().contains('session expired') ||
            failure.message.toLowerCase().contains('authentication') ||
            failure.message.toLowerCase().contains('login')) {
          emit(MediaAuthenticationError(failure.message));
        } else {
          emit(MediaError(failure.message));
        }
      },
      (mediaFiles) {
        emit(MediaLoaded(mediaFiles));
      },
    );
  }

  Future<void> _onUploadMediaFile(
    UploadMediaFile event,
    Emitter<MediaState> emit,
  ) async {
    try {
      // Start with 0% progress
      emit(
        MediaUploading(
          file: event.file,
          fileName: event.fileName,
          progress: 0.0,
        ),
      );

      final result = await useCases.uploadMedia(
        file: event.file,
        fileName: event.fileName,
        fileType: event.fileType,
        onProgress: (progress) {
          debugPrint(
            '📤 Upload progress: ${(progress * 100).toStringAsFixed(1)}%',
          );
          emit(
            MediaUploading(
              file: event.file,
              fileName: event.fileName,
              progress: progress,
            ),
          );
        },
      );

      await result.fold(
        (failure) async {
          debugPrint('🚨 Upload failed: ${failure.message}');
          emit(MediaError(failure.message));
        },
        (uploadedFile) async {
          debugPrint('✅ Upload successful, reloading media files...');

          // Complete progress to 100%
          emit(
            MediaUploading(
              file: event.file,
              fileName: event.fileName,
              progress: 1.0,
            ),
          );

          // Reload media files after successful upload
          final loadResult = await useCases.getMediaFiles();
          await loadResult.fold(
            (failure) async {
              debugPrint('🚨 Failed to reload media files: ${failure.message}');
              emit(MediaError(failure.message));
            },
            (mediaFiles) async {
              debugPrint('📦 Reloaded ${mediaFiles.length} media files');
              debugPrint('🔄 Emitting MediaUploadSuccess...');
              // Emit upload success state to show success message and update grid
              debugPrint('📦 Uploaded file: ${uploadedFile.fileName}');
              debugPrint('📦 Total files after reload: ${mediaFiles.length}');
              debugPrint('📦 First file in list: ${mediaFiles.first.fileName}');
              debugPrint('📦 About to emit MediaUploadSuccess state...');
              emit(
                MediaUploadSuccess(
                  uploadedFile: uploadedFile,
                  mediaFiles: mediaFiles,
                ),
              );
              debugPrint('✅ State transition completed');
            },
          );
        },
      );
    } catch (e) {
      debugPrint('🚨 Unexpected error in upload: $e');
      emit(MediaError('Unexpected error: $e'));
    }
  }

  Future<void> _onDeleteMediaFile(
    DeleteMediaFile event,
    Emitter<MediaState> emit,
  ) async {
    final result = await useCases.deleteMedia(event.fileId);

    result.fold(
      (failure) {
        emit(MediaError(failure.message));
      },
      (_) async {
        // Reload media files after successful deletion
        final loadResult = await useCases.getMediaFiles();
        loadResult.fold(
          (failure) {
            emit(MediaError(failure.message));
          },
          (mediaFiles) {
            emit(MediaLoaded(mediaFiles));
          },
        );
      },
    );
  }
}
