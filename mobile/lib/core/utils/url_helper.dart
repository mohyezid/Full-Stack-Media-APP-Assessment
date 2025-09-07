import '../constants/app_constants.dart';

class UrlHelper {
  /// Handles cases where the URL might already include base URL
  static String getFullUrl(String? url) {
    if (url == null || url.isEmpty) return '';

    // If the URL already starts with http or https, return as is
    if (url.startsWith('http://') || url.startsWith('https://')) {
      return url;
    }

    // If the URL starts with the media path, use appropriate base URL
    if (url.startsWith('/media/') || url.startsWith('media/')) {
      // Remove leading slash if present for consistency
      final cleanUrl = url.startsWith('/') ? url.substring(1) : url;
      // Media files are served from the auth server (port 8000) for avatars
      // but could be from media server (port 8001) for uploaded media
      // For now, assume avatars come from auth server
      return '${AppConstants.authBaseUrl}/$cleanUrl';
    }

    // For any other relative URL, prepend the full base URL
    return '${AppConstants.authBaseUrl}/$url';
  }

  /// Specifically for avatar URLs with fallback handling
  static String getAvatarUrl(String? avatarUrl) {
    if (avatarUrl == null || avatarUrl.isEmpty) return '';

    return getFullUrl(avatarUrl);
  }

  /// For media file URLs from the media server
  static String getMediaUrl(String? mediaUrl) {
    if (mediaUrl == null || mediaUrl.isEmpty) return '';

    // If the URL already starts with http or https, return as is
    if (mediaUrl.startsWith('http://') || mediaUrl.startsWith('https://')) {
      return mediaUrl;
    }

    // If the URL starts with the media path, use media base URL
    if (mediaUrl.startsWith('/media/') || mediaUrl.startsWith('media/')) {
      // Remove leading slash if present for consistency
      final cleanUrl =
          mediaUrl.startsWith('/') ? mediaUrl.substring(1) : mediaUrl;
      return '${AppConstants.mediaBaseUrl}/$cleanUrl';
    }

    // For any other relative URL, prepend the media base URL
    return '${AppConstants.mediaBaseUrl}/$mediaUrl';
  }
}
