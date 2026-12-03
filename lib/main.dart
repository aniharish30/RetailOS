import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'core/network/api_client.dart';
import 'core/theme/app_theme.dart';
import 'services/assistant_service.dart';
import 'services/auth_service.dart';
import 'services/auth_session_service.dart';
import 'services/chat_provider.dart';
import 'services/mock_data_service.dart';
import 'services/onboarding_service.dart';
import 'services/token_storage.dart';
import 'widgets/ai_assistant_overlay.dart';
import 'screens/splash/splash_screen.dart';

/// The app's real-API service stack, built once in main().
///
/// Kept as a single holder so the wiring lives in exactly one place:
/// one shared ApiClient -> AuthService / OnboardingService /
/// AssistantService -> AuthSessionService + ChatProvider (which share
/// the session for tenant context).
class AppServices {
  final AuthSessionService session;
  final ChatProvider chat;

  AppServices._(this.session, this.chat);

  factory AppServices.create() {
    final apiClient = ApiClient();
    final tokenStorage = SecureTokenStorage();
    final authService = AuthService(apiClient, tokenStorage);
    final onboardingService = OnboardingService(apiClient);
    final session = AuthSessionService(authService, onboardingService);
    final assistantService = AssistantService(apiClient);
    final chat = ChatProvider(assistantService, session);
    return AppServices._(session, chat);
  }
}

/// Builds the session service with the real API stack.
AuthSessionService createAuthSessionService() {
  return AppServices.create().session;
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

  final services = AppServices.create();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => MockDataService()),
        ChangeNotifierProvider<AuthSessionService>.value(
          value: services.session,
        ),
        ChangeNotifierProvider<ChatProvider>.value(value: services.chat),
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
      // The AI Assistant overlay floats above every route; it renders
      // only for authenticated users (see AiAssistantOverlay).
      builder: (context, child) =>
          AiAssistantOverlay(child: child ?? const SizedBox.shrink()),
      home: const SplashScreen(),
    );
  }
}
