import 'dart:io';
import '../entities/media_file.dart';

class MediaService {
  static const List<String> _imageExtensions = [
    'jpg',
    'jpeg',
    'png',
    'gif',
    'webp',
  ];
  static const List<String> _videoExtensions = [
    'mp4',
    'avi',
    'mov',
    'mkv',
    'webm',
  ];
  static const List<String> _audioExtensions = [
    'mp3',
    'wav',
    'aac',
    'm4a',
    'ogg',
  ];

  /// Determine file type from file extension
  static MediaType getFileTypeFromExtension(String fileName) {
    final extension = fileName.split('.').last.toLowerCase();

    if (_imageExtensions.contains(extension)) {
      return MediaType.image;
    } else if (_videoExtensions.contains(extension)) {
      return MediaType.video;
    } else if (_audioExtensions.contains(extension)) {
      return MediaType.audio;
    } else {
      return MediaType.image; // Default to image for unknown types
    }
  }

  /// Generate a clean file name with timestamp
  static String generateCleanFileName(
    String originalName,
    MediaType fileType,
    String source,
  ) {
    final extension = originalName.split('.').last.toLowerCase();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final typePrefix = _getTypePrefix(fileType);

    return '${typePrefix}_$timestamp.$extension';
  }

  /// Get type prefix for file naming
  static String _getTypePrefix(MediaType fileType) {
    switch (fileType) {
      case MediaType.image:
        return 'image';
      case MediaType.video:
        return 'video';
      case MediaType.audio:
        return 'audio';
    }
  }

  /// Get file size in bytes
  static Future<int> getFileSize(File file) async {
    return await file.length();
  }

  /// Validate file size against limits
  static bool isValidFileSize(int fileSize, MediaType fileType) {
    const int maxSize = 10 * 1024 * 1024; // 10MB for all types
    return fileSize <= maxSize;
  }

  /// Get supported file extensions for a specific type
  static List<String> getSupportedExtensions(MediaType fileType) {
    switch (fileType) {
      case MediaType.image:
        return _imageExtensions;
      case MediaType.video:
        return _videoExtensions;
      case MediaType.audio:
        return _audioExtensions;
    }
  }

  /// Get all supported file extensions
  static List<String> getAllSupportedExtensions() {
    return [..._imageExtensions, ..._videoExtensions, ..._audioExtensions];
  }

  /// Get file size limit in human readable format
  static String getFileSizeLimit() {
    return '10 MB';
  }

  /// Filter media files based on search query and filter type
  static List<MediaFile> filterMediaFiles(
    List<MediaFile> mediaFiles,
    String searchQuery,
    String filterType,
  ) {
    return mediaFiles.where((file) {
      final matchesSearch =
          searchQuery.isEmpty ||
          file.fileName.toLowerCase().contains(searchQuery.toLowerCase());

      final matchesFilter =
          filterType == 'All' ||
          (filterType == 'Images' && file.fileType == MediaType.image) ||
          (filterType == 'Videos' && file.fileType == MediaType.video) ||
          (filterType == 'Audio' && file.fileType == MediaType.audio);

      return matchesSearch && matchesFilter;
    }).toList();
  }

  /// Get filter options
  static List<String> getFilterOptions() {
    return ['All', 'Images', 'Videos', 'Audio'];
  }
}
