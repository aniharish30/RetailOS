import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'core/network/api_client.dart';
import 'core/theme/app_theme.dart';
import 'services/auth_service.dart';
import 'services/auth_session_service.dart';
import 'services/mock_data_service.dart';
import 'services/onboarding_service.dart';
import 'services/token_storage.dart';
import 'screens/splash/splash_screen.dart';

/// Builds the session service with the real API stack.
///
/// Kept as a top-level factory so the wiring lives in exactly one place:
/// ApiClient -> AuthService/OnboardingService -> AuthSessionService.
AuthSessionService createAuthSessionService() {
  final apiClient = ApiClient();
  final tokenStorage = SecureTokenStorage();
  final authService = AuthService(apiClient, tokenStorage);
  final onboardingService = OnboardingService(apiClient);
  return AuthSessionService(authService, onboardingService);
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Set system UI navigation bar & status bar overlays to match dark theme
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF141A17),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => MockDataService()),
        ChangeNotifierProvider<AuthSessionService>(
          create: (_) => createAuthSessionService(),
        ),
      ],
      child: const RetailOSApp(),
    ),
  );
}

class RetailOSApp extends StatelessWidget {
  const RetailOSApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RetailOS',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const SplashScreen(),
    );
  }
}
