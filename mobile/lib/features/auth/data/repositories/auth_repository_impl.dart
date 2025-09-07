import 'dart:io';
import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;

  AuthRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, User>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await remoteDataSource.login(
        email: email,
        password: password,
      );

      if (response.success && response.user != null) {
        return Right(
          User(
            id: response.user!.id,
            email: response.user!.email,
            username: response.user!.username,
            firstName: response.user!.firstName,
            lastName: response.user!.lastName,
            avatarUrl: response.user!.avatarUrl,
          ),
        );
      } else {
        return Left(AuthFailure(response.error ?? 'Login failed'));
      }
    } catch (e) {
      return Left(UnknownFailure('Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, User>> register({
    required String email,
    required String username,
    required String firstName,
    required String lastName,
    required String password,
    required String confirmPassword,
    File? avatarImage,
  }) async {
    try {
      final response = await remoteDataSource.register(
        email: email,
        username: username,
        firstName: firstName,
        lastName: lastName,
        password: password,
        confirmPassword: confirmPassword,
        avatarImage: avatarImage,
      );

      if (response.success && response.user != null) {
        return Right(
          User(
            id: response.user!.id,
            email: response.user!.email,
            username: response.user!.username,
            firstName: response.user!.firstName,
            lastName: response.user!.lastName,
            avatarUrl: response.user!.avatarUrl,
          ),
        );
      } else {
        return Left(AuthFailure(response.error ?? 'Registration failed'));
      }
    } catch (e) {
      return Left(UnknownFailure('Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, bool>> isAuthenticated() async {
    try {
      final isAuth = await remoteDataSource.isAuthenticated();
      return Right(isAuth);
    } catch (e) {
      return Left(UnknownFailure('Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, User?>> getCurrentUser() async {
    try {
      final userData = await remoteDataSource.getCurrentUser();
      if (userData != null) {
        return Right(
          User(
            id: userData.id,
            email: userData.email,
            username: userData.username,
            firstName: userData.firstName,
            lastName: userData.lastName,
            avatarUrl: userData.avatarUrl,
          ),
        );
      }
      return const Right(null);
    } catch (e) {
      return Left(UnknownFailure('Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, User>> updateProfile({
    String? firstName,
    String? lastName,
    File? avatarImage,
  }) async {
    try {
      final response = await remoteDataSource.updateProfile(
        firstName: firstName,
        lastName: lastName,
        avatarImage: avatarImage,
      );

      if (response.success && response.user != null) {
        return Right(
          User(
            id: response.user!.id,
            email: response.user!.email,
            username: response.user!.username,
            firstName: response.user!.firstName,
            lastName: response.user!.lastName,
            avatarUrl: response.user!.avatarUrl,
          ),
        );
      } else {
        return Left(AuthFailure(response.error ?? 'Profile update failed'));
      }
    } catch (e) {
      return Left(UnknownFailure('Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      await remoteDataSource.logout();
      return const Right(null);
    } catch (e) {
      return Left(UnknownFailure('Unexpected error: $e'));
    }
  }
}
