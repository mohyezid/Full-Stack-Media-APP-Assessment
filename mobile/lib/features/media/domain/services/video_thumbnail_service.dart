import 'dart:io';
import 'package:video_thumbnail/video_thumbnail.dart';
// ignore: depend_on_referenced_packages
import 'package:path_provider/path_provider.dart';

class VideoThumbnailService {
  static final Map<String, String> _thumbnailCache = {};

  /// Generate thumbnail for video file
  static Future<String?> generateThumbnail(String videoPath) async {
    try {
      // Check cache first
      if (_thumbnailCache.containsKey(videoPath)) {
        return _thumbnailCache[videoPath];
      }

      // Get temporary directory for thumbnail storage
      final directory = await getTemporaryDirectory();
      final thumbnailPath = '${directory.path}/thumbnails';

      // Create thumbnails directory if it doesn't exist
      final thumbnailDir = Directory(thumbnailPath);
      if (!await thumbnailDir.exists()) {
        await thumbnailDir.create(recursive: true);
      }

      // Generate thumbnail
      final thumbnailFile = await VideoThumbnail.thumbnailFile(
        video: videoPath,
        thumbnailPath: thumbnailPath,
        imageFormat: ImageFormat.JPEG,
        quality: 75,
        maxWidth: 300,
        maxHeight: 200,
      );

      if (thumbnailFile != null) {
        // Cache the thumbnail path
        _thumbnailCache[videoPath] = thumbnailFile;
        return thumbnailFile;
      }

      return null;
    } catch (e) {
      return null;
    }
  }

  /// Generate thumbnail for network video URL
  static Future<String?> generateNetworkThumbnail(String videoUrl) async {
    try {
      // Check cache first
      if (_thumbnailCache.containsKey(videoUrl)) {
        return _thumbnailCache[videoUrl];
      }

      // Get temporary directory for thumbnail storage
      final directory = await getTemporaryDirectory();
      final thumbnailPath = '${directory.path}/thumbnails';

      // Create thumbnails directory if it doesn't exist
      final thumbnailDir = Directory(thumbnailPath);
      if (!await thumbnailDir.exists()) {
        await thumbnailDir.create(recursive: true);
      }

      // Generate thumbnail from network URL
      final thumbnailFile = await VideoThumbnail.thumbnailFile(
        video: videoUrl,
        thumbnailPath: thumbnailPath,
        imageFormat: ImageFormat.JPEG,
        quality: 75,
        maxWidth: 300,
        maxHeight: 200,
      );

      if (thumbnailFile != null) {
        // Cache the thumbnail path
        _thumbnailCache[videoUrl] = thumbnailFile;
        return thumbnailFile;
      }

      return null;
    } catch (e) {
      return null;
    }
  }

  /// Clear thumbnail cache
  static void clearCache() {
    _thumbnailCache.clear();
  }

  /// Remove specific thumbnail from cache
  static void removeFromCache(String key) {
    _thumbnailCache.remove(key);
  }
}
