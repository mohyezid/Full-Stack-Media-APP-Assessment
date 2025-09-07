import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class StorageService {
  final FlutterSecureStorage _secureStorage;

  StorageService(this._secureStorage);

  // Token storage
  Future<void> storeAccessToken(String token) async {
    await _secureStorage.write(key: 'access_token', value: token);
  }

  Future<void> storeRefreshToken(String token) async {
    await _secureStorage.write(key: 'refresh_token', value: token);
  }

  Future<String?> getAccessToken() async {
    return await _secureStorage.read(key: 'access_token');
  }

  Future<String?> getRefreshToken() async {
    return await _secureStorage.read(key: 'refresh_token');
  }

  // User data storage
  Future<void> storeUserData({
    required String userId,
    required String email,
    required String username,
  }) async {
    await _secureStorage.write(key: 'user_id', value: userId);
    await _secureStorage.write(key: 'user_email', value: email);
    await _secureStorage.write(key: 'username', value: username);
  }

  Future<Map<String, String?>> getUserData() async {
    return {
      'user_id': await _secureStorage.read(key: 'user_id'),
      'user_email': await _secureStorage.read(key: 'user_email'),
      'username': await _secureStorage.read(key: 'username'),
    };
  }

  // Clear all stored data
  Future<void> clearAll() async {
    await _secureStorage.deleteAll();
  }

  // Clear specific keys
  Future<void> clearTokens() async {
    await _secureStorage.delete(key: 'access_token');
    await _secureStorage.delete(key: 'refresh_token');
  }

  Future<void> clearUserData() async {
    await _secureStorage.delete(key: 'user_id');
    await _secureStorage.delete(key: 'user_email');
    await _secureStorage.delete(key: 'username');
  }
}
