import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import '../core/network/token_storage.dart';
import '../models/auth_response.dart';
import '../models/user.dart';
import '../services/auth_service.dart';

/// Holds authentication state, first-launch onboarding state, and admin/shopping mode.
class AuthProvider extends ChangeNotifier {
  AuthProvider({
    required this.authService,
    required this.tokenStorage,
    required ApiClient apiClient,
  }) {
    apiClient.onSessionExpired = _handleSessionExpired;
  }

  static const String _onboardingKey = 'has_seen_onboarding';

  final AuthService authService;
  final TokenStorage tokenStorage;

  bool _isInitializing = true;
  bool _hasSeenOnboarding = false;
  bool _showLoginAfterOnboarding = false;
  String? _startupError;
  User? _user;
  bool _inAdminView = false;

  bool get isInitializing => _isInitializing;
  bool get hasSeenOnboarding => _hasSeenOnboarding;
  bool get showLoginAfterOnboarding => _showLoginAfterOnboarding;
  String? get startupError => _startupError;
  User? get user => _user;
  bool get isLoggedIn => _user != null;
  bool get isAdmin => _user?.isAdmin ?? false;
  bool get inAdminView => isAdmin && _inAdminView;

  /// Restores onboarding state and any existing user session on app launch.
  Future<void> init() async {
    _isInitializing = true;
    _startupError = null;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    _hasSeenOnboarding = prefs.getBool(_onboardingKey) ?? false;

    final hasTokens = await tokenStorage.hasTokens();
    if (!hasTokens) {
      _user = null;
      _inAdminView = false;
      _isInitializing = false;
      notifyListeners();
      return;
    }

    try {
      // Calling /api/Auth/me also exercises ApiClient's automatic rotating refresh if needed.
      final profile = await authService.getMe();
      _user = profile;
      _inAdminView = profile.isAdmin;
      _hasSeenOnboarding = true;
      _showLoginAfterOnboarding = false;
      _startupError = null;
    } on ApiException catch (error) {
      if (error.statusCode == 401) {
        // Server rejected the session (and automatic refresh failed); drop cleanly to guest.
        await tokenStorage.clearTokens();
        _user = null;
        _inAdminView = false;
        _startupError = null;
      } else {
        // Temporary offline or server failure — preserve stored tokens and offer Retry / Guest.
        _startupError = error.message;
      }
    } catch (_) {
      _startupError =
          'Cannot reach the server. Check your connection and try again.';
    }

    _isInitializing = false;
    notifyListeners();
  }

  /// Lets the user browse as a guest when startup restore failed due to a network error,
  /// without wiping valid stored tokens.
  void continueAsGuestAfterStartupError() {
    _startupError = null;
    _user = null;
    _inAdminView = false;
    notifyListeners();
  }

  /// Marks onboarding complete and transitions the first-launch flow to Login.
  Future<void> completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardingKey, true);
    _hasSeenOnboarding = true;
    _showLoginAfterOnboarding = true;
    notifyListeners();
  }

  /// Skips the post-onboarding Login screen and enters Customer Home as a guest.
  void skipPostOnboardingLogin() {
    _showLoginAfterOnboarding = false;
    notifyListeners();
  }

  Future<User> login({
    required String email,
    required String password,
  }) async {
    final response = await authService.login(
      email: email,
      password: password,
    );
    await _applyAuthResponse(response);
    return response.user;
  }

  Future<User> register({
    required String fullName,
    required String email,
    required String password,
    String? phone,
  }) async {
    final response = await authService.register(
      fullName: fullName,
      email: email,
      password: password,
      phone: phone,
    );
    await _applyAuthResponse(response);
    return response.user;
  }

  /// Manually rotates tokens via ApiClient's single-flight lock and refreshes user data.
  Future<AuthResponse> refreshSession() async {
    final response = await authService.refreshSession();
    _user = response.user;
    if (!response.user.isAdmin) {
      _inAdminView = false;
    }
    notifyListeners();
    return response;
  }

  /// Updates fullName, phone, and address via PUT /api/Auth/me and syncs local state.
  Future<User> updateProfile({
    required String fullName,
    String? phone,
    String? address,
  }) async {
    final updated = await authService.updateProfile(
      fullName: fullName,
      phone: phone,
      address: address,
    );
    _user = updated;
    notifyListeners();
    return updated;
  }

  /// Best-effort profile refresh (e.g. after Checkout with saveAddress = true).
  Future<void> reloadProfile() async {
    if (_user == null) return;
    try {
      final fresh = await authService.getMe();
      _user = fresh;
      notifyListeners();
    } catch (_) {
      // Non-critical: keep existing cached profile if refresh fails transiently.
    }
  }

  /// Logs out on the server (best-effort) and always clears local session state.
  Future<void> logout() async {
    try {
      await authService.logout();
    } catch (_) {
      // Never trap the user logged in if offline or the token already expired.
    }

    await tokenStorage.clearTokens();
    _user = null;
    _inAdminView = false;
    _showLoginAfterOnboarding = false;
    _startupError = null;
    notifyListeners();
  }

  void switchToShopping() {
    if (!isAdmin) return;
    _inAdminView = false;
    notifyListeners();
  }

  void switchToAdmin() {
    if (!isAdmin) return;
    _inAdminView = true;
    notifyListeners();
  }

  Future<void> _applyAuthResponse(AuthResponse response) async {
    await tokenStorage.saveTokens(
      accessToken: response.token,
      refreshToken: response.refreshToken,
    );
    _user = response.user;
    _inAdminView = response.user.isAdmin;
    _showLoginAfterOnboarding = false;
    _startupError = null;
    notifyListeners();
  }

  void _handleSessionExpired() {
    if (_user == null && !_inAdminView) return;
    _user = null;
    _inAdminView = false;
    notifyListeners();
  }
}
