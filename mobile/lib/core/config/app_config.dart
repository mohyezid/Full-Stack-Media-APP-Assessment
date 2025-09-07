import '../services/service_container.dart';

class AppConfig {
  static final ServiceContainer _services = ServiceContainer();
  static Function()? _onTokenExpired;

  static Future<void> initialize({Function()? onTokenExpired}) async {
    _onTokenExpired = onTokenExpired;

    // Initialize services
    await _services.initialize();

    // Initialize auth service
    _services.authService.initialize(onTokenExpired: _onTokenExpired);

    // Add media auth interceptor after auth service is initialized
    _services.addMediaAuthInterceptor();
  }

  static ServiceContainer get services => _services;

  static void dispose() {
    _services.dispose();
  }
}
