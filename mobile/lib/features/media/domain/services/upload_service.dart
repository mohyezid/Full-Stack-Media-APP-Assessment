import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import '../entities/media_file.dart';
import 'media_service.dart';

class UploadService {
  /// Handle image upload from gallery
  static Future<File?> pickImageFromGallery() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image != null) {
        return File(image.path);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to pick image from gallery: $e');
    }
  }

  /// Handle image upload from camera
  static Future<File?> pickImageFromCamera() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image != null) {
        return File(image.path);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to capture image: $e');
    }
  }

  /// Handle video upload from gallery
  static Future<File?> pickVideoFromGallery() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? video = await picker.pickVideo(
        source: ImageSource.gallery,
        maxDuration: const Duration(minutes: 10),
      );

      if (video != null) {
        return File(video.path);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to pick video from gallery: $e');
    }
  }

  /// Handle video upload from camera
  static Future<File?> pickVideoFromCamera() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? video = await picker.pickVideo(
        source: ImageSource.camera,
        maxDuration: const Duration(minutes: 10),
      );

      if (video != null) {
        return File(video.path);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to capture video: $e');
    }
  }

  /// Handle audio upload from gallery using FilePicker
  static Future<PlatformFile?> pickAudioFromGallery() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.audio,
        allowMultiple: false,
      );

      if (result != null && result.files.isNotEmpty) {
        return result.files.first;
      }
      return null;
    } catch (e) {
      throw Exception('Failed to pick audio from gallery: $e');
    }
  }

  /// Prepare file for upload
  static Future<UploadPreparation> prepareFileForUpload(
    File file,
    String source,
  ) async {
    final originalName = file.path.split('/').last;
    final fileType = MediaService.getFileTypeFromExtension(originalName);
    final fileName = MediaService.generateCleanFileName(
      originalName,
      fileType,
      source,
    );
    final fileSize = await MediaService.getFileSize(file);

    // Validate file size
    if (!MediaService.isValidFileSize(fileSize, fileType)) {
      throw Exception(
        'File size exceeds the limit of ${MediaService.getFileSizeLimit()}',
      );
    }

    return UploadPreparation(
      file: file,
      fileName: fileName,
      fileType: fileType,
      fileSize: fileSize,
    );
  }

  /// Prepare PlatformFile for upload (for FilePicker results)
  static Future<UploadPreparation> preparePlatformFileForUpload(
    PlatformFile platformFile,
    String source,
  ) async {
    final file = File(platformFile.path!);
    final originalName = platformFile.name;
    final fileType = MediaService.getFileTypeFromExtension(originalName);
    final fileName = MediaService.generateCleanFileName(
      originalName,
      fileType,
      source,
    );
    final fileSize = await MediaService.getFileSize(file);

    // Validate file size
    if (!MediaService.isValidFileSize(fileSize, fileType)) {
      throw Exception(
        'File size exceeds the limit of ${MediaService.getFileSizeLimit()}',
      );
    }

    return UploadPreparation(
      file: file,
      fileName: fileName,
      fileType: fileType,
      fileSize: fileSize,
    );
  }
}

/// Data class for upload preparation
class UploadPreparation {
  final File file;
  final String fileName;
  final MediaType fileType;
  final int fileSize;

  const UploadPreparation({
    required this.file,
    required this.fileName,
    required this.fileType,
    required this.fileSize,
  });
}
