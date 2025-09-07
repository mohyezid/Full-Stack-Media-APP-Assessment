class AppConstants {
  // API Base URLs
  static const String mediaBaseUrl = 'http://localhost:8001';
  static const String authBaseUrl = 'http://localhost:8000';

  // Media API Endpoints
  static const String listMediaEndpoint = '/api/media/files/';
  static const String uploadMediaEndpoint = '/api/media/upload/';
  static const String mediaDetailEndpoint = '/api/media/files/';
  static const String bulkDeleteEndpoint = '/api/media/bulk-delete/';
  static const String mediaStatsEndpoint = '/api/media/stats/';

  // Media Collections Endpoints
  static const String collectionsEndpoint = '/api/media/collections/';
  static const String collectionDetailEndpoint = '/api/media/collections/';

  // Auth Endpoints
  static const String loginEndpoint = '/api/auth/login/';
  static const String registerEndpoint = '/api/auth/register/';
  static const String logoutEndpoint = '/api/auth/logout/';
  static const String refreshEndpoint = '/api/auth/refresh/';
  static const String verifyTokenEndpoint = '/api/auth/verify/';

  // User Profile Endpoints
  static const String userProfileEndpoint = '/api/auth/profile/';
  static const String userDetailEndpoint = '/api/auth/users/';

  // Password Management Endpoints
  static const String passwordChangeEndpoint = '/api/auth/password/change/';
  static const String passwordResetEndpoint = '/api/auth/password/reset/';
  static const String passwordResetConfirmEndpoint =
      '/api/auth/password/reset/confirm/';

  // File size limits (in bytes)
  static const int maxFileSize = 10 * 1024 * 1024; // 10MB
  static const int maxImageSize = 10 * 1024 * 1024;
  static const int maxVideoSize = 10 * 1024 * 1024;
  static const int maxAudioSize = 10 * 1024 * 1024;

  // Supported file types
  static const List<String> supportedImageTypes = [
    '.jpg',
    '.jpeg',
    '.png',
    '.gif',
  ];
  static const List<String> supportedVideoTypes = ['.mp4', '.webm', '.mov'];
  static const List<String> supportedAudioTypes = ['.mp3', '.m4a', '.wav'];
}
