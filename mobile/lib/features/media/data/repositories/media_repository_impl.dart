import 'dart:io';
import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/media_file.dart';
import '../../domain/repositories/media_repository.dart';
import '../datasources/media_remote_data_source.dart';

class MediaRepositoryImpl implements MediaRepository {
  final MediaRemoteDataSource remoteDataSource;

  MediaRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<MediaFile>>> getMediaFiles({
    String? search,
    String? filter,
    int? page,
  }) async {
    try {
      final mediaFiles = await remoteDataSource.getMediaFiles(
        search: search,
        filter: filter,
        page: page,
      );
      return Right(mediaFiles.map((model) => model.toEntity()).toList());
    } on AuthFailure catch (e) {
      return Left(AuthFailure(e.message));
    } on ValidationFailure catch (e) {
      return Left(ValidationFailure(e.message));
    } on NetworkFailure catch (e) {
      return Left(NetworkFailure(e.message));
    } on ServerFailure catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, MediaFile>> uploadMedia({
    required File file,
    required String fileName,
    required String fileType,
    void Function(double progress)? onProgress,
  }) async {
    try {
      final mediaFile = await remoteDataSource.uploadMedia(
        file: file,
        fileName: fileName,
        fileType: fileType,
        onProgress: onProgress,
      );
      return Right(mediaFile.toEntity());
    } on AuthFailure catch (e) {
      return Left(AuthFailure(e.message));
    } on ValidationFailure catch (e) {
      return Left(ValidationFailure(e.message));
    } on NetworkFailure catch (e) {
      return Left(NetworkFailure(e.message));
    } on ServerFailure catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteMedia(String fileId) async {
    try {
      await remoteDataSource.deleteMedia(fileId);
      return const Right(null);
    } on AuthFailure catch (e) {
      return Left(AuthFailure(e.message));
    } on ValidationFailure catch (e) {
      return Left(ValidationFailure(e.message));
    } on NetworkFailure catch (e) {
      return Left(NetworkFailure(e.message));
    } on ServerFailure catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> bulkDeleteMedia(List<String> fileIds) async {
    try {
      await remoteDataSource.bulkDeleteMedia(fileIds);
      return const Right(null);
    } on AuthFailure catch (e) {
      return Left(AuthFailure(e.message));
    } on ValidationFailure catch (e) {
      return Left(ValidationFailure(e.message));
    } on NetworkFailure catch (e) {
      return Left(NetworkFailure(e.message));
    } on ServerFailure catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Unexpected error: $e'));
    }
  }
}
