import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/error_parser.dart';
import '../models/media_file_model.dart';

abstract class MediaRemoteDataSource {
  Future<List<MediaFileModel>> getMediaFiles({
    String? search,
    String? filter,
    int? page,
  });

  Future<MediaFileModel> uploadMedia({
    required File file,
    required String fileName,
    required String fileType,
    void Function(double progress)? onProgress,
  });

  Future<void> deleteMedia(String fileId);
  Future<void> bulkDeleteMedia(List<String> fileIds);
}

class MediaRemoteDataSourceImpl implements MediaRemoteDataSource {
  final Dio dio;

  MediaRemoteDataSourceImpl({required this.dio});

  @override
  Future<List<MediaFileModel>> getMediaFiles({
    String? search,
    String? filter,
    int? page,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }
      if (filter != null && filter != 'All') {
        queryParams['file_type'] = filter.toLowerCase();
      }
      if (page != null) {
        queryParams['page'] = page;
      }

      final response = await dio.get(
        AppConstants.listMediaEndpoint,
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        debugPrint('GET media files response: ${response.data}');
        final List<dynamic> data = response.data['results'] ?? response.data;
        debugPrint('Parsing results: $data');

        try {
          return data.map((json) {
            debugPrint('Parsing individual item: $json');
            return MediaFileModel.fromJson(json);
          }).toList();
        } catch (e) {
          debugPrint('Error parsing media files: $e');
          debugPrint('Response data structure: $data');
          throw ServerFailure('Failed to parse media files response: $e');
        }
      } else {
        throw ServerFailure('Failed to fetch media files');
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw AuthFailure('Unauthorized');
      } else {
        throw NetworkFailure('Network error: ${e.message}');
      }
    } catch (e) {
      throw UnknownFailure('Unexpected error: $e');
    }
  }

  @override
  Future<MediaFileModel> uploadMedia({
    required File file,
    required String fileName,
    required String fileType,
    void Function(double progress)? onProgress,
  }) async {
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(file.path, filename: fileName),
        'file_type': fileType,
      });

      final response = await dio.post(
        AppConstants.uploadMediaEndpoint,
        data: formData,
        onSendProgress: (int sent, int total) {
          if (onProgress != null && total > 0) {
            final progress = sent / total;
            onProgress(progress);
          }
        },
      );

      if (response.statusCode == 201) {
        debugPrint('Upload response data: ${response.data}');
        debugPrint('Parsing data field: ${response.data['data']}');
        try {
          return MediaFileModel.fromJson(response.data['data']);
        } catch (e) {
          debugPrint('Error parsing MediaFileModel: $e');
          debugPrint('Response data structure: ${response.data['data']}');
          throw ServerFailure('Failed to parse upload response: $e');
        }
      } else {
        throw ServerFailure('Upload failed');
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 400) {
        final data = e.response?.data;
        final errorMessage = ErrorParser.getReadableErrorMessage(data);
        throw ServerFailure(errorMessage);
      } else if (e.response?.statusCode == 401) {
        throw AuthFailure('Unauthorized');
      } else {
        throw NetworkFailure('Network error: ${e.message}');
      }
    } catch (e) {
      throw UnknownFailure('Unexpected error: $e');
    }
  }

  @override
  Future<void> deleteMedia(String fileId) async {
    try {
      final response = await dio.delete(
        '${AppConstants.mediaDetailEndpoint}$fileId/',
      );

      if (response.statusCode != 204) {
        throw ServerFailure('Delete failed');
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw AuthFailure('Unauthorized');
      } else if (e.response?.statusCode == 404) {
        throw ServerFailure('File not found');
      } else {
        throw NetworkFailure('Network error: ${e.message}');
      }
    } catch (e) {
      throw UnknownFailure('Unexpected error: $e');
    }
  }

  @override
  Future<void> bulkDeleteMedia(List<String> fileIds) async {
    try {
      final response = await dio.post(
        AppConstants.bulkDeleteEndpoint,
        data: {'file_ids': fileIds},
      );

      if (response.statusCode != 200) {
        throw ServerFailure('Bulk delete failed');
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw AuthFailure('Unauthorized');
      } else {
        throw NetworkFailure('Network error: ${e.message}');
      }
    } catch (e) {
      throw UnknownFailure('Unexpected error: $e');
    }
  }
}
