import 'package:flutter/foundation.dart';

import '../core/network/api_exception.dart';
import '../models/order.dart';
import '../models/user.dart';
import '../services/order_service.dart';

/// Holds customer order history synced with AuthProvider.
/// Tracks [_loadedUserId] so GET /api/Orders runs once per user login/restore
/// and clears cleanly on logout/session expiry.
class OrdersProvider extends ChangeNotifier {
  OrdersProvider({required this.orderService});

  final OrderService orderService;

  List<OrderSummary> _orders = const [];
  int? _loadedUserId;
  bool _isLoading = false;
  String? _errorMessage;

  List<OrderSummary> get orders => _orders;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void syncWithAuth(User? user) {
    if (user == null) {
      if (_loadedUserId == null &&
          _orders.isEmpty &&
          _errorMessage == null &&
          !_isLoading) {
        return;
      }
      _loadedUserId = null;
      _orders = const [];
      _isLoading = false;
      _errorMessage = null;
      notifyListeners();
      return;
    }

    if (user.id == _loadedUserId) {
      return;
    }

    _loadedUserId = user.id;
    loadOrders();
  }

  Future<void> loadOrders({bool showSpinner = true}) async {
    if (_loadedUserId == null) return;

    if (showSpinner) {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();
    }

    try {
      _orders = await orderService.getMyOrders();
      _errorMessage = null;
    } on ApiException catch (error) {
      _errorMessage = error.message;
    } catch (_) {
      _errorMessage = 'Could not load your orders. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Inserts a newly placed order at the top or updates an existing summary
  /// (e.g. after payment or cancellation) without waiting for a full list reload.
  void upsertOrder(OrderDetail detail) {
    final summary = detail.toSummary();
    final updated = List<OrderSummary>.from(_orders);
    final index = updated.indexWhere((o) => o.id == detail.id);
    if (index >= 0) {
      updated[index] = summary;
    } else {
      updated.insert(0, summary);
    }
    _orders = updated;
    _errorMessage = null;
    notifyListeners();
  }

  /// Cancels a Pending order and updates the local list immediately.
  Future<OrderDetail> cancelOrder(int orderId) async {
    final cancelled = await orderService.cancelOrder(orderId);
    upsertOrder(cancelled);
    return cancelled;
  }
}
