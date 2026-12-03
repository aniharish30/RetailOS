import 'package:flutter/foundation.dart';

import '../core/network/api_exception.dart';
import '../models/auth_models.dart';
import 'auth_service.dart';
import 'onboarding_service.dart';

/// Where the app should send the user, based on the session state.
enum SessionStatus {
  /// Startup check has not finished yet.
  unknown,

  /// No valid session — show welcome/login.
  unauthenticated,

  /// Signed in, but no business yet — show onboarding.
  needsOnboarding,

  /// Signed in with a business — show the dashboard.
  authenticated,
}

/// Holds the app's session state and is the single source of truth for
/// "who is signed in, and which business/branch are they in".
///
/// Provided above the app with Provider (same ChangeNotifier pattern as
/// the existing MockDataService). Other modules keep using
/// MockDataService until their own API milestones; this service only
/// owns identity/session/onboarding state.
class AuthSessionService extends ChangeNotifier {
  final AuthService authService;
  final OnboardingService onboardingService;

  AuthSessionService(this.authService, this.onboardingService);

  SessionStatus _status = SessionStatus.unknown;
  AppUser? _user;
  String? _lastError;
  bool _isBusy = false;

  SessionStatus get status => _status;
  AppUser? get user => _user;
  String? get lastError => _lastError;
  bool get isBusy => _isBusy;

  bool get isAuthenticated => _status == SessionStatus.authenticated;
  BusinessSummary? get currentBusiness => _user?.currentBusiness;
  BranchSummary? get currentBranch => _user?.currentBranch;

  /// Startup session restoration.
  ///
  /// - No stored refresh token → unauthenticated.
  /// - Stored tokens → validate with GET /auth/me. The API client
  ///   automatically refreshes an expired access token once.
  /// - /auth/me succeeds → authenticated (has business) or
  ///   needsOnboarding (no memberships yet).
  /// - /auth/me returns 401 even after refresh → the session is gone:
  ///   tokens are cleared by the refresh flow; go unauthenticated.
  /// - Network failure → unauthenticated with [lastError] set, so the
  ///   login screen can explain that the server was unreachable rather
  ///   than claiming the user is signed out for another reason.
  Future<void> restoreSession() async {
    if (_status != SessionStatus.unknown) return;

    try {
      if (!await authService.hasStoredSession) {
        _setStatus(SessionStatus.unauthenticated);
        return;
      }

      final user = await authService.getCurrentUser();
      _user = user;
      _lastError = null;
      _setStatus(
        user.hasBusiness
            ? SessionStatus.authenticated
            : SessionStatus.needsOnboarding,
      );
    } on ApiException catch (e) {
      _user = null;
      _lastError = e.isNetworkError || e.isTimeout ? e.message : null;
      _setStatus(SessionStatus.unauthenticated);
    } catch (_) {
      // Storage plugin unavailable (e.g. unsupported platform state) or
      // any other unexpected failure: treat as signed out rather than
      // leaving the app stuck on the splash screen.
      _user = null;
      _setStatus(SessionStatus.unauthenticated);
    }
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    await _runBusy(() async {
      final result = await authService.login(email: email, password: password);
      _user = result.user;
      _lastError = null;
      _setStatus(
        result.user.hasBusiness
            ? SessionStatus.authenticated
            : SessionStatus.needsOnboarding,
      );
    });
  }

  Future<void> signUp({
    required String email,
    required String password,
    required String name,
    String? phone,
  }) async {
    await _runBusy(() async {
      final result = await authService.register(
        email: email,
        password: password,
        name: name,
        phone: phone,
      );
      _user = result.user;
      _lastError = null;
      // A freshly registered account has no business yet.
      _setStatus(SessionStatus.needsOnboarding);
    });
  }

  /// Creates the business via the backend onboarding transaction, then
  /// reloads the user from /auth/me so the session holds the real
  /// membership/business/branch returned by the server.
  Future<OnboardingResult> completeOnboarding({
    required String name,
    required String category,
    String? branchName,
    String? branchLocation,
    String? branchPhone,
    String currency = 'INR',
  }) async {
    late OnboardingResult result;
    await _runBusy(() async {
      result = await onboardingService.createBusiness(
        name: name,
        category: category,
        branchName: branchName,
        branchLocation: branchLocation,
        branchPhone: branchPhone,
        currency: currency,
      );

      _user = await authService.getCurrentUser();
      _lastError = null;
      _setStatus(SessionStatus.authenticated);
    });
    return result;
  }

  Future<void> signOut() async {
    await authService.logout();
    _user = null;
    _lastError = null;
    _setStatus(SessionStatus.unauthenticated);
  }

  Future<void> _runBusy(Future<void> Function() action) async {
    _isBusy = true;
    notifyListeners();
    try {
      await action();
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  void _setStatus(SessionStatus status) {
    _status = status;
    notifyListeners();
  }
}
