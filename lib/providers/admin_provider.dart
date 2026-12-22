import 'package:flutter/foundation.dart';

import '../core/network/api_exception.dart';
import '../models/admin_models.dart';
import '../models/user.dart';
import '../services/admin_service.dart';

/// Holds Admin dashboard summary, users list, and cross-tab refresh signals.
/// Strictly gated by `user.isAdmin == true` so non-admin customers never trigger
/// any /api/admin/* or /api/Users requests (zero accidental 403 calls).
class AdminProvider extends ChangeNotifier {
  AdminProvider({required this.adminService});

  final AdminService adminService;

  int? _loadedAdminId;

  AdminSummary? _summary;
  bool _isLoadingSummary = false;
  String? _summaryError;

  List<User> _users = const [];
  bool _isLoadingUsers = false;
  String? _usersError;
  bool _hasLoadedUsers = false;

  // Monotonic counters let Orders/Products tabs refresh smoothly after mutations anywhere.
  int _ordersVersion = 0;
  int _productsVersion = 0;

  AdminSummary? get summary => _summary;
  bool get isLoadingSummary => _isLoadingSummary;
  String? get summaryError => _summaryError;

  List<User> get users => _users;
  bool get isLoadingUsers => _isLoadingUsers;
  String? get usersError => _usersError;
  bool get hasLoadedUsers => _hasLoadedUsers;

  int get ordersVersion => _ordersVersion;
  int get productsVersion => _productsVersion;

  /// Syncs with AuthProvider. Loads summary ONLY for Admin users, and clears all
  /// cached admin state immediately on logout or non-admin login.
  void syncWithAuth(User? user) {
    if (user == null || !user.isAdmin) {
      if (_loadedAdminId == null &&
          _summary == null &&
          _users.isEmpty &&
          _summaryError == null &&
          _usersError == null &&
          !_isLoadingSummary &&
          !_isLoadingUsers) {
        return;
      }
      _loadedAdminId = null;
      _summary = null;
      _isLoadingSummary = false;
      _summaryError = null;
      _users = const [];
      _isLoadingUsers = false;
      _usersError = null;
      _hasLoadedUsers = false;
      notifyListeners();
      return;
    }

    if (user.id == _loadedAdminId) {
      return;
    }

    _loadedAdminId = user.id;
    loadSummary();
  }

  Future<void> loadSummary({bool showSpinner = true}) async {
    if (_loadedAdminId == null) return;

    if (showSpinner) {
      _isLoadingSummary = true;
      _summaryError = null;
      notifyListeners();
    }

    try {
      _summary = await adminService.getSummary();
      _summaryError = null;
    } on ApiException catch (error) {
      _summaryError = error.message;
    } catch (_) {
      _summaryError = 'Could not load dashboard summary. Please try again.';
    } finally {
      _isLoadingSummary = false;
      notifyListeners();
    }
  }

  Future<void> loadUsers({bool showSpinner = true}) async {
    if (_loadedAdminId == null) return;

    if (showSpinner) {
      _isLoadingUsers = true;
      _usersError = null;
      notifyListeners();
    }

    try {
      _users = await adminService.getUsers();
      _hasLoadedUsers = true;
      _usersError = null;
    } on ApiException catch (error) {
      _usersError = error.message;
    } catch (_) {
      _usersError = 'Could not load users. Please try again.';
    } finally {
      _isLoadingUsers = false;
      notifyListeners();
    }
  }

  Future<User> updateUserRole(int userId, String role) async {
    final updated = await adminService.updateUserRole(userId, role);
    final nextUsers = List<User>.from(_users);
    final idx = nextUsers.indexWhere((u) => u.id == userId);
    if (idx >= 0) {
      nextUsers[idx] = updated;
      _users = nextUsers;
    }
    notifyListeners();
    // Customer count on the dashboard changes when toggling User <-> Admin.
    loadSummary(showSpinner: false);
    return updated;
  }

  /// Signals that an order status or cancellation changed so Dashboard & Orders tab stay synced.
  void notifyOrdersChanged() {
    _ordersVersion++;
    notifyListeners();
    loadSummary(showSpinner: false);
  }

  /// Signals that a product was added, edited, toggled, or restocked so Dashboard & Products stay synced.
  void notifyProductsChanged() {
    _productsVersion++;
    notifyListeners();
    loadSummary(showSpinner: false);
  }
}
