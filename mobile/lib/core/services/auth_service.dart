import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/app_constants.dart';
import '../utils/error_parser.dart';

class AuthService {
  final Dio _dio;
  final FlutterSecureStorage _secureStorage;

  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _tokenExpiryKey = 'token_expiry';
  static const String _userIdKey = 'user_id';
  static const String _userEmailKey = 'user_email';
  static const String _usernameKey = 'username';

  AuthService({Dio? dio, FlutterSecureStorage? secureStorage})
    : _dio = dio ?? Dio(),
      _secureStorage = secureStorage ?? const FlutterSecureStorage();

  // Callback for when user needs to be logged out due to token expiry
  Function()? _onTokenExpired;

  // Initialize auth service with base URL and token expiry callback
  void initialize({Function()? onTokenExpired}) {
    _onTokenExpired = onTokenExpired;
    _dio.options.baseUrl = AppConstants.authBaseUrl;
    _dio.options.connectTimeout = const Duration(seconds: 30);
    _dio.options.receiveTimeout = const Duration(seconds: 30);

    // Add request interceptor to include auth token
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await getAccessToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          if (error.response?.statusCode == 401) {
            // Token expired, try to refresh
            final refreshed = await _refreshToken();
            if (refreshed) {
              // Retry the original request with new token
              final token = await getAccessToken();
              error.requestOptions.headers['Authorization'] = 'Bearer $token';
              try {
                final response = await _dio.fetch(error.requestOptions);
                handler.resolve(response);
                return;
              } catch (retryError) {
                // If retry also fails, proceed with logout
                await _handleTokenExpiry();
                handler.next(error);
                return;
              }
            } else {
              // Refresh failed, logout user
              await _handleTokenExpiry();
            }
          }
          handler.next(error);
        },
      ),
    );
  }

  // Handle token expiry by logging out and notifying the app
  Future<void> _handleTokenExpiry() async {
    await logout();
    _onTokenExpired?.call();
  }

  // Login user
  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        AppConstants.loginEndpoint,
        data: {'email': email, 'password': password},
      );

      if (response.statusCode == 200) {
        final responseData = response.data;

        // Handle the current response structure: { message, user, tokens }
        final tokens = responseData['tokens'];
        final user = responseData['user'];

        // Store tokens and user data
        await _secureStorage.write(
          key: _accessTokenKey,
          value: tokens['access'],
        );
        await _secureStorage.write(
          key: _refreshTokenKey,
          value: tokens['refresh'],
        );

        final expiryTime = DateTime.now().add(const Duration(hours: 1));
        await _secureStorage.write(
          key: _tokenExpiryKey,
          value: expiryTime.millisecondsSinceEpoch.toString(),
        );

        await _secureStorage.write(
          key: _userIdKey,
          value: user['id'].toString(),
        );
        await _secureStorage.write(key: _userEmailKey, value: user['email']);
        await _secureStorage.write(key: _usernameKey, value: user['username']);

        // Store first name, last name, and avatar for persistence
        await _secureStorage.write(
          key: 'user_first_name',
          value: user['first_name'] ?? '',
        );
        await _secureStorage.write(
          key: 'user_last_name',
          value: user['last_name'] ?? '',
        );
        await _secureStorage.write(
          key: 'user_avatar',
          value: user['avatar'] ?? '',
        );

        return AuthResponse(
          success: true,
          user: UserData(
            id: user['id'].toString(),
            email: user['email'],
            username: user['username'],
            firstName: user['first_name'] ?? '',
            lastName: user['last_name'] ?? '',
            avatarUrl: user['avatar'],
          ),
        );
      } else {
        return AuthResponse(success: false, error: 'Login failed');
      }
    } on DioException catch (e) {
      return AuthResponse(success: false, error: _handleDioError(e));
    } catch (e) {
      return AuthResponse(success: false, error: 'Unexpected error: $e');
    }
  }

  // Register user
  Future<AuthResponse> register({
    required String email,
    required String username,
    required String firstName,
    required String lastName,
    required String password,
    required String confirmPassword,
    File? avatarImage,
  }) async {
    try {
      // Prepare form data
      final formData = FormData.fromMap({
        'email': email,
        'username': username,
        'first_name': firstName,
        'last_name': lastName,
        'password': password,
        'password2': confirmPassword, // Add password confirmation field
      });

      // Add avatar image if provided
      if (avatarImage != null) {
        final fileName = avatarImage.path.split('/').last;
        formData.files.add(
          MapEntry(
            'avatar',
            await MultipartFile.fromFile(avatarImage.path, filename: fileName),
          ),
        );
      }

      final response = await _dio.post(
        AppConstants.registerEndpoint,
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );

      if (response.statusCode == 201) {
        final responseData = response.data;

        // Handle the register response structure: { success, message, data: { access, refresh, user } }
        final data = responseData['data'];
        final user = data['user'];

        // For register, tokens are directly in data
        final tokens = {'access': data['access'], 'refresh': data['refresh']};

        // Store tokens and user data
        await _secureStorage.write(
          key: _accessTokenKey,
          value: tokens['access'],
        );
        await _secureStorage.write(
          key: _refreshTokenKey,
          value: tokens['refresh'],
        );

        final expiryTime = DateTime.now().add(const Duration(hours: 1));
        await _secureStorage.write(
          key: _tokenExpiryKey,
          value: expiryTime.millisecondsSinceEpoch.toString(),
        );

        await _secureStorage.write(
          key: _userIdKey,
          value: user['id'].toString(),
        );
        await _secureStorage.write(key: _userEmailKey, value: user['email']);
        await _secureStorage.write(key: _usernameKey, value: user['username']);

        // Store first name, last name, and avatar for persistence
        await _secureStorage.write(
          key: 'user_first_name',
          value: user['first_name'] ?? '',
        );
        await _secureStorage.write(
          key: 'user_last_name',
          value: user['last_name'] ?? '',
        );
        await _secureStorage.write(
          key: 'user_avatar',
          value: user['avatar'] ?? '',
        );

        return AuthResponse(
          success: true,
          user: UserData(
            id: user['id'].toString(),
            email: user['email'],
            username: user['username'],
            firstName: user['first_name'] ?? '',
            lastName: user['last_name'] ?? '',
            avatarUrl: user['avatar'],
          ),
        );
      } else {
        return AuthResponse(success: false, error: 'Registration failed');
      }
    } on DioException catch (e) {
      return AuthResponse(success: false, error: _handleDioError(e));
    } catch (e) {
      return AuthResponse(success: false, error: 'Unexpected error: $e');
    }
  }

  // Check if user is authenticated and token is not expired
  Future<bool> isAuthenticated() async {
    final token = await getAccessToken();
    if (token == null || token.isEmpty) {
      return false;
    }

    // Check if token is expired
    final isExpired = await _isTokenExpired();
    if (isExpired) {
      // Try to refresh the token
      final refreshed = await _refreshToken();
      if (!refreshed) {
        // Refresh failed, user needs to login again
        await _handleTokenExpiry();
        return false;
      }
    }

    return true;
  }

  // Check if the stored token is expired
  Future<bool> _isTokenExpired() async {
    final expiryString = await _secureStorage.read(key: _tokenExpiryKey);
    if (expiryString == null) {
      return true; // No expiry time stored, consider expired
    }

    try {
      final expiryTime = DateTime.fromMillisecondsSinceEpoch(
        int.parse(expiryString),
      );
      return DateTime.now().isAfter(expiryTime);
    } catch (e) {
      return true; // Error parsing, consider expired
    }
  }

  // Get current user data
  Future<UserData?> getCurrentUser() async {
    try {
      final userId = await _secureStorage.read(key: _userIdKey);
      final email = await _secureStorage.read(key: _userEmailKey);
      final username = await _secureStorage.read(key: _usernameKey);
      final firstName = await _secureStorage.read(key: 'user_first_name');
      final lastName = await _secureStorage.read(key: 'user_last_name');
      final avatar = await _secureStorage.read(key: 'user_avatar');

      if (userId != null && email != null && username != null) {
        return UserData(
          id: userId,
          email: email,
          username: username,
          firstName: firstName ?? '',
          lastName: lastName ?? '',
          avatarUrl: avatar,
        );
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Get access token
  Future<String?> getAccessToken() async {
    return await _secureStorage.read(key: _accessTokenKey);
  }

  // Public method to refresh token (for media service)
  Future<bool> refreshToken() async {
    return await _refreshToken();
  }

  // Update user profile
  Future<AuthResponse> updateProfile({
    String? firstName,
    String? lastName,
    File? avatarImage,
  }) async {
    try {
      final formData = FormData();

      if (firstName != null) {
        formData.fields.add(MapEntry('first_name', firstName));
      }
      if (lastName != null) {
        formData.fields.add(MapEntry('last_name', lastName));
      }
      if (avatarImage != null) {
        final fileName = avatarImage.path.split('/').last;
        formData.files.add(
          MapEntry(
            'avatar',
            await MultipartFile.fromFile(avatarImage.path, filename: fileName),
          ),
        );
      }

      final response = await _dio.patch(
        AppConstants.userProfileEndpoint,
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );

      if (response.statusCode == 200) {
        final responseData = response.data;

        // The backend returns user data directly, not wrapped in a 'user' key
        final userData = responseData;

        // Update stored user data - need to get current user data first
        final currentUser = await getCurrentUser();
        final userId = currentUser?.id ?? userData['id']?.toString() ?? '';
        final email = currentUser?.email ?? userData['email'] ?? '';
        final username = currentUser?.username ?? userData['username'] ?? '';

        // Store updated data
        await _secureStorage.write(key: _userIdKey, value: userId);
        await _secureStorage.write(key: _userEmailKey, value: email);
        await _secureStorage.write(key: _usernameKey, value: username);
        await _secureStorage.write(
          key: 'user_first_name',
          value: userData['first_name'] ?? '',
        );
        await _secureStorage.write(
          key: 'user_last_name',
          value: userData['last_name'] ?? '',
        );
        await _secureStorage.write(
          key: 'user_avatar',
          value: userData['avatar'] ?? '',
        );

        return AuthResponse(
          success: true,
          user: UserData(
            id: userId,
            email: email,
            username: username,
            firstName: userData['first_name'] ?? '',
            lastName: userData['last_name'] ?? '',
            avatarUrl: userData['avatar'],
          ),
        );
      } else {
        return AuthResponse(success: false, error: 'Profile update failed');
      }
    } on DioException catch (e) {
      return AuthResponse(success: false, error: _handleDioError(e));
    } catch (e) {
      return AuthResponse(success: false, error: 'Unexpected error: $e');
    }
  }

  // Refresh token
  Future<bool> _refreshToken() async {
    try {
      final refreshToken = await _secureStorage.read(key: _refreshTokenKey);
      if (refreshToken == null) return false;

      final response = await _dio.post(
        AppConstants.refreshEndpoint,
        data: {'refresh': refreshToken},
      );

      if (response.statusCode == 200) {
        final newAccessToken = response.data['access'];
        await _secureStorage.write(key: _accessTokenKey, value: newAccessToken);

        // Update token expiry time
        final expiryTime = DateTime.now().add(const Duration(hours: 1));
        await _secureStorage.write(
          key: _tokenExpiryKey,
          value: expiryTime.millisecondsSinceEpoch.toString(),
        );

        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // Logout user
  Future<void> logout() async {
    await _secureStorage.delete(key: _accessTokenKey);
    await _secureStorage.delete(key: _refreshTokenKey);
    await _secureStorage.delete(key: _tokenExpiryKey);
    await _secureStorage.delete(key: _userIdKey);
    await _secureStorage.delete(key: _userEmailKey);
    await _secureStorage.delete(key: _usernameKey);
    await _secureStorage.delete(key: 'user_first_name');
    await _secureStorage.delete(key: 'user_last_name');
    await _secureStorage.delete(key: 'user_avatar');
  }

  // Handle Dio errors
  String _handleDioError(DioException error) {
    if (error.response != null) {
      final data = error.response!.data;
      return ErrorParser.getReadableErrorMessage(data);
    }

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Connection timeout. Please check your internet connection.';
      case DioExceptionType.connectionError:
        return 'Connection error. Please check your internet connection.';
      default:
        return 'Network error occurred.';
    }
  }
}

// Data models
class AuthResponse {
  final bool success;
  final UserData? user;
  final String? error;

  AuthResponse({required this.success, this.user, this.error});
}

class UserData {
  final String id;
  final String email;
  final String username;
  final String firstName;
  final String lastName;
  final String? avatarUrl;

  UserData({
    required this.id,
    required this.email,
    required this.username,
    required this.firstName,
    required this.lastName,
    this.avatarUrl,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'username': username,
      'first_name': firstName,
      'last_name': lastName,
      'avatar': avatarUrl,
    };
  }

  factory UserData.fromJson(Map<String, dynamic> json) {
    return UserData(
      id: json['id'].toString(),
      email: json['email'] ?? '',
      username: json['username'] ?? '',
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      avatarUrl: json['avatar'],
    );
  }
}
