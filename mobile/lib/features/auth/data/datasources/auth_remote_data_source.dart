import 'dart:io';
import '../../../../core/services/auth_service.dart';

abstract class AuthRemoteDataSource {
  Future<AuthResponse> login({required String email, required String password});

  Future<AuthResponse> register({
    required String email,
    required String username,
    required String firstName,
    required String lastName,
    required String password,
    required String confirmPassword,
    File? avatarImage,
  });

  Future<AuthResponse> updateProfile({
    String? firstName,
    String? lastName,
    File? avatarImage,
  });

  Future<bool> isAuthenticated();
  Future<UserData?> getCurrentUser();
  Future<void> logout();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final AuthService _authService;

  AuthRemoteDataSourceImpl(this._authService);

  @override
  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    return await _authService.login(email: email, password: password);
  }

  @override
  Future<AuthResponse> register({
    required String email,
    required String username,
    required String firstName,
    required String lastName,
    required String password,
    required String confirmPassword,
    File? avatarImage,
  }) async {
    return await _authService.register(
      email: email,
      username: username,
      firstName: firstName,
      lastName: lastName,
      password: password,
      confirmPassword: confirmPassword,
      avatarImage: avatarImage,
    );
  }

  @override
  Future<bool> isAuthenticated() async {
    return await _authService.isAuthenticated();
  }

  @override
  Future<UserData?> getCurrentUser() async {
    return await _authService.getCurrentUser();
  }

  @override
  Future<AuthResponse> updateProfile({
    String? firstName,
    String? lastName,
    File? avatarImage,
  }) async {
    return await _authService.updateProfile(
      firstName: firstName,
      lastName: lastName,
      avatarImage: avatarImage,
    );
  }

  @override
  Future<void> logout() async {
    await _authService.logout();
  }
}
