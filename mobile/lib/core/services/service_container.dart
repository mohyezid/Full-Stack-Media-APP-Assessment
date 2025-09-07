import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:dio/dio.dart';

import '../network/dio_client.dart';
import 'auth_service.dart';
import 'storage_service.dart';
import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/media/data/datasources/media_remote_data_source.dart';
import '../../features/media/data/repositories/media_repository_impl.dart';
import '../../features/media/data/repositories/audio_recording_repository_impl.dart';
import '../../features/media/domain/repositories/media_repository.dart';
import '../../features/media/domain/repositories/audio_recording_repository.dart';
import '../../features/media/domain/usecases/audio_recording_use_cases.dart';
import '../../features/media/domain/usecases/media_use_cases.dart';
import '../../features/auth/domain/usecases/auth_use_cases.dart';

class ServiceContainer {
  // Singleton instance
  static final ServiceContainer _instance = ServiceContainer._internal();
  factory ServiceContainer() => _instance;
  ServiceContainer._internal();

  // Services
  late final FlutterSecureStorage _secureStorage;
  late final StorageService _storageService;
  late final DioClient _dioClient;
  late final AuthService _authService;
  late final AuthRemoteDataSource _authRemoteDataSource;
  late final AuthRepository _authRepository;
  late final MediaRemoteDataSource _mediaRemoteDataSource;
  late final MediaRepository _mediaRepository;
  late final AudioRecordingRepository _audioRecordingRepository;
  late final AudioRecordingUseCases _audioRecordingUseCases;
  late final MediaUseCases _mediaUseCases;
  late final AuthUseCases _authUseCases;

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    // Core services
    _secureStorage = const FlutterSecureStorage();
    _storageService = StorageService(_secureStorage);

    // Network
    _dioClient = DioClient();

    // Auth service
    _authService = AuthService(
      dio: _dioClient.authDio,
      secureStorage: _secureStorage,
    );

    // Data sources
    _authRemoteDataSource = AuthRemoteDataSourceImpl(_authService);
    _mediaRemoteDataSource = MediaRemoteDataSourceImpl(
      dio: _dioClient.mediaDio,
    );

    // Repositories
    _authRepository = AuthRepositoryImpl(
      remoteDataSource: _authRemoteDataSource,
    );
    _mediaRepository = MediaRepositoryImpl(
      remoteDataSource: _mediaRemoteDataSource,
    );
    _audioRecordingRepository = AudioRecordingRepositoryImpl();

    // Use Cases
    _audioRecordingUseCases = AudioRecordingUseCases(_audioRecordingRepository);
    _mediaUseCases = MediaUseCases(_mediaRepository);
    _authUseCases = AuthUseCases(_authRepository);

    _initialized = true;
  }

  /// Adds authentication interceptor to media Dio client
  void addMediaAuthInterceptor() {
    final interceptor = InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _authService.getAccessToken();
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (error, handler) async {
        if (error.response?.statusCode == 401) {
          // Token expired, try to refresh
          final refreshed = await _authService.refreshToken();
          if (refreshed) {
            // Retry the original request with new token
            final token = await _authService.getAccessToken();
            error.requestOptions.headers['Authorization'] = 'Bearer $token';
            try {
              final response = await _dioClient.mediaDio.fetch(
                error.requestOptions,
              );
              handler.resolve(response);
              return;
            } catch (retryError) {
              // If retry also fails, proceed with logout
              await _authService.logout();
              handler.next(error);
              return;
            }
          } else {
            // Refresh failed, logout user
            await _authService.logout();
          }
        }
        handler.next(error);
      },
    );

    _dioClient.addMediaInterceptor(interceptor);
  }

  // Getters
  FlutterSecureStorage get secureStorage => _secureStorage;
  StorageService get storageService => _storageService;
  DioClient get dioClient => _dioClient;
  AuthService get authService => _authService;
  AuthRepository get authRepository => _authRepository;
  MediaRepository get mediaRepository => _mediaRepository;
  AudioRecordingRepository get audioRecordingRepository =>
      _audioRecordingRepository;
  AudioRecordingUseCases get audioRecordingUseCases => _audioRecordingUseCases;
  MediaUseCases get mediaUseCases => _mediaUseCases;
  AuthUseCases get authUseCases => _authUseCases;

  void dispose() {
    _dioClient.dispose();
    _initialized = false;
  }
}
