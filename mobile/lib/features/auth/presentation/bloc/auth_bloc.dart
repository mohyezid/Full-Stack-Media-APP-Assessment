import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/user.dart';
import '../../domain/usecases/auth_use_cases.dart';

// Events
abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AuthCheckRequested extends AuthEvent {}

class LoginRequested extends AuthEvent {
  final String email;
  final String password;

  const LoginRequested({required this.email, required this.password});

  @override
  List<Object?> get props => [email, password];
}

class SignUpRequested extends AuthEvent {
  final String email;
  final String username;
  final String firstName;
  final String lastName;
  final String password;
  final String confirmPassword;
  final File? avatarImage;

  const SignUpRequested({
    required this.email,
    required this.username,
    required this.firstName,
    required this.lastName,
    required this.password,
    required this.confirmPassword,
    this.avatarImage,
  });

  @override
  List<Object?> get props => [
    email,
    username,
    firstName,
    lastName,
    password,
    confirmPassword,
    avatarImage,
  ];
}

class LogoutRequested extends AuthEvent {}

class UpdateProfileRequested extends AuthEvent {
  final String? firstName;
  final String? lastName;
  final File? avatarImage;

  const UpdateProfileRequested({
    this.firstName,
    this.lastName,
    this.avatarImage,
  });

  @override
  List<Object?> get props => [firstName, lastName, avatarImage];
}

// States
abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthAuthenticated extends AuthState {
  final User user;

  const AuthAuthenticated({required this.user});

  @override
  List<Object?> get props => [user];
}

class AuthUnauthenticated extends AuthState {}

class AuthError extends AuthState {
  final String message;

  const AuthError(this.message);

  @override
  List<Object?> get props => [message];
}

// BLoC
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthUseCases _authUseCases;

  AuthBloc({required AuthUseCases authUseCases})
    : _authUseCases = authUseCases,
      super(AuthInitial()) {
    on<AuthCheckRequested>(_onAuthCheckRequested);
    on<LoginRequested>(_onLoginRequested);
    on<SignUpRequested>(_onSignUpRequested);
    on<LogoutRequested>(_onLogoutRequested);
    on<UpdateProfileRequested>(_onUpdateProfileRequested);
  }

  Future<void> _onAuthCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());

    final result = await _authUseCases.isAuthenticated();
    await result.fold((failure) async => emit(AuthError(failure.message)), (
      isAuthenticated,
    ) async {
      if (isAuthenticated) {
        final userResult = await _authUseCases.getCurrentUser();
        if (!emit.isDone) {
          userResult.fold((failure) => emit(AuthUnauthenticated()), (user) {
            if (user != null) {
              emit(AuthAuthenticated(user: user));
            } else {
              emit(AuthUnauthenticated());
            }
          });
        }
      } else {
        if (!emit.isDone) {
          emit(AuthUnauthenticated());
        }
      }
    });
  }

  Future<void> _onLoginRequested(
    LoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());

    final result = await _authUseCases.login(
      email: event.email,
      password: event.password,
    );

    if (!emit.isDone) {
      result.fold(
        (failure) => emit(AuthError(failure.message)),
        (user) => emit(AuthAuthenticated(user: user)),
      );
    }
  }

  Future<void> _onSignUpRequested(
    SignUpRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());

    final result = await _authUseCases.register(
      email: event.email,
      username: event.username,
      firstName: event.firstName,
      lastName: event.lastName,
      password: event.password,
      confirmPassword: event.confirmPassword,
      avatar: event.avatarImage,
    );

    if (!emit.isDone) {
      result.fold(
        (failure) => emit(AuthError(failure.message)),
        (user) => emit(AuthAuthenticated(user: user)),
      );
    }
  }

  Future<void> _onLogoutRequested(
    LogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());

    final result = await _authUseCases.logout();
    if (!emit.isDone) {
      result.fold(
        (failure) => emit(AuthError(failure.message)),
        (_) => emit(AuthUnauthenticated()),
      );
    }
  }

  Future<void> _onUpdateProfileRequested(
    UpdateProfileRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());

    final result = await _authUseCases.updateProfile(
      firstName: event.firstName,
      lastName: event.lastName,
      avatar: event.avatarImage,
    );

    if (!emit.isDone) {
      result.fold(
        (failure) => emit(AuthError(failure.message)),
        (user) => emit(AuthAuthenticated(user: user)),
      );
    }
  }
}
