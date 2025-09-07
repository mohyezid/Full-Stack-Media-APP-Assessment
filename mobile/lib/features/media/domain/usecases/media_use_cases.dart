import 'dart:io';
import 'package:dartz/dartz.dart';
import '../entities/media_file.dart';
import '../repositories/media_repository.dart';
import '../../../../core/errors/failures.dart';

class MediaUseCases {
  final MediaRepository _repository;

  MediaUseCases(this._repository);

  Future<Either<Failure, List<MediaFile>>> getMediaFiles({
    String? search,
    String? filter,
    int? page,
  }) async {
    return await _repository.getMediaFiles(
      search: search,
      filter: filter,
      page: page,
    );
  }

  Future<Either<Failure, MediaFile>> uploadMedia({
    required File file,
    required String fileName,
    required String fileType,
    void Function(double progress)? onProgress,
  }) async {
    return await _repository.uploadMedia(
      file: file,
      fileName: fileName,
      fileType: fileType,
      onProgress: onProgress,
    );
  }

  Future<Either<Failure, void>> deleteMedia(String fileId) async {
    return await _repository.deleteMedia(fileId);
  }

  Future<Either<Failure, void>> bulkDeleteMedia(List<String> fileIds) async {
    return await _repository.bulkDeleteMedia(fileIds);
  }

  // Utility methods for client-side operations
  List<MediaFile> filterMediaByType(
    List<MediaFile> mediaFiles,
    String? filter,
  ) {
    if (filter == null || filter.isEmpty) return mediaFiles;

    return mediaFiles.where((file) {
      switch (filter.toLowerCase()) {
        case 'images':
          return file.fileType.toString().toLowerCase().contains('image');
        case 'videos':
          return file.fileType.toString().toLowerCase().contains('video');
        case 'audio':
          return file.fileType.toString().toLowerCase().contains('audio');
        default:
          return true;
      }
    }).toList();
  }

  List<MediaFile> searchMedia(List<MediaFile> mediaFiles, String? query) {
    if (query == null || query.isEmpty) return mediaFiles;

    final lowercaseQuery = query.toLowerCase();
    return mediaFiles.where((file) {
      return file.fileName.toLowerCase().contains(lowercaseQuery);
    }).toList();
  }
}
