import 'dart:io';
import 'package:dartz/dartz.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';
import '../../../../core/errors/failures.dart';

class AuthUseCases {
  final AuthRepository _repository;

  AuthUseCases(this._repository);

  Future<Either<Failure, User>> login({
    required String email,
    required String password,
  }) async {
    return await _repository.login(email: email, password: password);
  }

  Future<Either<Failure, User>> register({
    required String email,
    required String password,
    required String confirmPassword,
    required String username,
    required String firstName,
    required String lastName,
    File? avatar,
  }) async {
    return await _repository.register(
      email: email,
      password: password,
      confirmPassword: confirmPassword,
      username: username,
      firstName: firstName,
      lastName: lastName,
      avatarImage: avatar,
    );
  }

  Future<Either<Failure, void>> logout() async {
    return await _repository.logout();
  }

  Future<Either<Failure, User?>> getCurrentUser() async {
    return await _repository.getCurrentUser();
  }

  Future<Either<Failure, User>> updateProfile({
    String? firstName,
    String? lastName,
    File? avatar,
  }) async {
    return await _repository.updateProfile(
      firstName: firstName,
      lastName: lastName,
      avatarImage: avatar,
    );
  }

  Future<Either<Failure, bool>> isAuthenticated() async {
    return await _repository.isAuthenticated();
  }
}
