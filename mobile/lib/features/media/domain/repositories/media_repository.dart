import 'dart:io';
import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/media_file.dart';

abstract class MediaRepository {
  Future<Either<Failure, List<MediaFile>>> getMediaFiles({
    String? search,
    String? filter,
    int? page,
  });

  Future<Either<Failure, MediaFile>> uploadMedia({
    required File file,
    required String fileName,
    required String fileType,
    void Function(double progress)? onProgress,
  });

  Future<Either<Failure, void>> deleteMedia(String fileId);
  Future<Either<Failure, void>> bulkDeleteMedia(List<String> fileIds);
}
