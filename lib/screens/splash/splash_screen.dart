import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../services/auth_session_service.dart';
import '../../widgets/retailos_logo.dart';
import '../main_shell.dart';
import '../onboarding/business_type_screen.dart';
import 'welcome_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  Timer? _minimumDisplayTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _controller.forward();

    _restoreSessionAndRoute();
  }

  /// Restores the saved session (validating it with GET /auth/me via the
  /// session service) and routes accordingly:
  /// - authenticated    -> MainShell (dashboard)
  /// - needsOnboarding -> business onboarding
  /// - unauthenticated -> WelcomeScreen
  ///
  /// The splash branding is shown for at least ~1.2s while this runs.
  Future<void> _restoreSessionAndRoute() async {
    final startedAt = DateTime.now();

    SessionStatus status = SessionStatus.unauthenticated;
    try {
      final session = context.read<AuthSessionService>();
      await session.restoreSession();
      status = session.status;
    } catch (_) {
      // No session provider in scope (e.g. widget tests pumping the app
      // shell directly): fall back to the signed-out flow.
      status = SessionStatus.unauthenticated;
    }

    final elapsed = DateTime.now().difference(startedAt);
    const minimumDisplay = Duration(milliseconds: 1200);
    if (elapsed < minimumDisplay) {
      // Cancellable wait: if the screen is disposed first (app closed,
      // or a widget test tearing down), the timer is cancelled in
      // dispose() and this future simply never completes.
      final completer = Completer<void>();
      _minimumDisplayTimer = Timer(minimumDisplay - elapsed, () {
        if (!completer.isCompleted) completer.complete();
      });
      await completer.future;
      _minimumDisplayTimer = null;
    }

    if (!mounted) return;

    final Widget destination;
    switch (status) {
      case SessionStatus.authenticated:
        destination = const MainShell();
        break;
      case SessionStatus.needsOnboarding:
        destination = const BusinessTypeScreen();
        break;
      default:
        destination = const WelcomeScreen();
        break;
    }

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => destination,
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
  }

  @override
  void dispose() {
    _minimumDisplayTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Center Brand & Tagline
          Center(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: const RetailOSLogo(
                iconSize: 80,
                fontSize: 32,
                showTagline: true,
              ),
            ),
          ),

          // Bottom Loading Indicator
          Positioned(
            bottom: 64,
            left: 0,
            right: 0,
            child: Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                  backgroundColor: AppColors.primary.withOpacity(0.15),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
