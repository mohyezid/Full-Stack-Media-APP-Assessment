import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/config/app_config.dart';
import 'core/utils/error_parser.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/media/presentation/bloc/media_bloc.dart';
import 'features/media/presentation/pages/media_library_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize app configuration
  await AppConfig.initialize();

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppWrapper();
  }
}

class AppWrapper extends StatefulWidget {
  const AppWrapper({super.key});

  @override
  State<AppWrapper> createState() => _AppWrapperState();
}

class _AppWrapperState extends State<AppWrapper> {
  late AuthBloc _authBloc;
  late MediaBloc _mediaBloc;

  @override
  void initState() {
    super.initState();
    _initializeBLoCs();
  }

  void _initializeBLoCs() {
    // Get services from container
    final services = AppConfig.services;

    // Create BLoCs
    _authBloc = AuthBloc(authUseCases: services.authUseCases)
      ..add(AuthCheckRequested());
    _mediaBloc = MediaBloc(useCases: services.mediaUseCases);
  }

  @override
  void dispose() {
    _authBloc.close();
    _mediaBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: _authBloc),
        BlocProvider<MediaBloc>.value(value: _mediaBloc),
      ],
      child: MaterialApp(
        title: 'Media App',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
          scaffoldBackgroundColor: const Color(0xFF1A1A1A),
        ),
        home: const SessionListener(child: AuthWrapper()),
        routes: {
          '/home': (context) => const MediaLibraryPage(),
          '/login': (context) => const LoginPage(),
        },
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      buildWhen: (previous, current) {
        // Only rebuild when switching between major auth states
        // Don't rebuild for loading/error states during login/signup
        if (current is AuthLoading && previous is! AuthInitial) {
          return false; // Don't rebuild for login loading
        }
        if (current is AuthError) {
          return false; // Don't rebuild for login errors
        }
        return true;
      },
      builder: (context, state) {
        if (state is AuthLoading) {
          return const Scaffold(
            backgroundColor: Color(0xFF1A1A1A),
            body: Center(
              child: CircularProgressIndicator(color: Color(0xFF4CAF50)),
            ),
          );
        }

        if (state is AuthAuthenticated) {
          return const MediaLibraryPage();
        }

        // Show login for unauthenticated, error, or initial states
        return const LoginPage();
      },
    );
  }
}

class SessionListener extends StatefulWidget {
  final Widget child;

  const SessionListener({super.key, required this.child});

  @override
  State<SessionListener> createState() => _SessionListenerState();
}

class _SessionListenerState extends State<SessionListener> {
  bool _hasShownSessionExpiredMessage = false;

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        // Show session expired message only once when transitioning to unauthenticated
        if (state is AuthUnauthenticated && !_hasShownSessionExpiredMessage) {
          _hasShownSessionExpiredMessage = true;

          // Use a post frame callback to ensure the scaffold is ready
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              CustomSnackBar.showError(
                context,
                'Session expired. Please login again.',
              );
            }
          });
        }

        // Reset the flag when user becomes authenticated
        if (state is AuthAuthenticated) {
          _hasShownSessionExpiredMessage = false;
        }
      },
      child: widget.child,
    );
  }
}
