import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../constants/app_constants.dart';

class DioClient {
  late final Dio _authDio;
  late final Dio _mediaDio;

  DioClient() {
    _initializeAuthDio();
    _initializeMediaDio();
  }

  Dio get authDio => _authDio;
  Dio get mediaDio => _mediaDio;

  void _initializeAuthDio() {
    _authDio = Dio();
    _authDio.options = BaseOptions(
      baseUrl: AppConstants.authBaseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );

    if (kDebugMode) {
      _authDio.interceptors.add(
        LogInterceptor(
          requestBody: true,
          responseBody: true,
          requestHeader: true,
          responseHeader: false,
          error: true,
          logPrint: (obj) => debugPrint('[AUTH DIO] $obj'),
        ),
      );
    }
  }

  void _initializeMediaDio() {
    _mediaDio = Dio();
    _mediaDio.options = BaseOptions(
      baseUrl: AppConstants.mediaBaseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(
        minutes: 5,
      ), // Longer timeout for file uploads
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );

    if (kDebugMode) {
      _mediaDio.interceptors.add(
        LogInterceptor(
          requestBody: false, // Don't log file upload bodies
          responseBody: true,
          requestHeader: true,
          responseHeader: false,
          error: true,
          logPrint: (obj) => debugPrint('[MEDIA DIO] $obj'),
        ),
      );
    }
  }

  void addAuthInterceptor(InterceptorsWrapper interceptor) {
    _authDio.interceptors.add(interceptor);
  }

  void addMediaInterceptor(InterceptorsWrapper interceptor) {
    _mediaDio.interceptors.add(interceptor);
  }

  void dispose() {
    _authDio.close();
    _mediaDio.close();
  }
}
