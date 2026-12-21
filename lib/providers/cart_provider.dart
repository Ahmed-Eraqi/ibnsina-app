import 'package:flutter/foundation.dart';

import '../core/network/api_exception.dart';
import '../models/cart.dart';
import '../models/user.dart';
import '../services/cart_service.dart';

/// Holds live cart state synced with AuthProvider.
/// Tracks [_loadedUserId] so GET /api/Cart only fires once per user login/restore
/// rather than on unrelated auth notifications like Admin/Shopping switches.
class CartProvider extends ChangeNotifier {
  CartProvider({required this.cartService});

  final CartService cartService;

  Cart _cart = const Cart.empty();
  int? _loadedUserId;
  bool _isLoading = false;
  bool _isClearing = false;
  String? _errorMessage;
  final Set<int> _busyItemIds = {};

  Cart get cart => _cart;
  List<CartItem> get items => _cart.items;
  double get totalAmount => _cart.totalAmount;
  int get itemCount => _cart.itemCount;
  bool get canCheckout => _cart.canCheckout;
  bool get isLoading => _isLoading;
  bool get isClearing => _isClearing;
  String? get errorMessage => _errorMessage;

  bool isItemBusy(int cartItemId) => _busyItemIds.contains(cartItemId);

  /// Called when AuthProvider changes. Loads cart once per user id, clears on logout.
  void syncWithAuth(User? user) {
    if (user == null) {
      if (_loadedUserId == null &&
          _cart.isEmpty &&
          _errorMessage == null &&
          !_isLoading) {
        return;
      }
      _loadedUserId = null;
      _cart = const Cart.empty();
      _isLoading = false;
      _isClearing = false;
      _errorMessage = null;
      _busyItemIds.clear();
      notifyListeners();
      return;
    }

    if (user.id == _loadedUserId) {
      return;
    }

    _loadedUserId = user.id;
    loadCart();
  }

  Future<void> loadCart({bool showSpinner = true}) async {
    if (_loadedUserId == null) return;

    if (showSpinner) {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();
    }

    try {
      _cart = await cartService.getCart();
      _errorMessage = null;
    } on ApiException catch (error) {
      _errorMessage = error.message;
    } catch (_) {
      _errorMessage = 'Could not load your cart. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Adds [quantity] of [productId] and reloads the server-calculated cart totals.
  /// Throws [ApiException] so the caller can display a readable SnackBar.
  Future<void> addItem({
    required int productId,
    int quantity = 1,
  }) async {
    await cartService.addItem(productId: productId, quantity: quantity);
    // Refresh full cart so itemCount, totalAmount, and canCheckout stay authoritative.
    _cart = await cartService.getCart();
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> updateQuantity({
    required int cartItemId,
    required int quantity,
  }) async {
    if (_busyItemIds.contains(cartItemId)) return;

    _busyItemIds.add(cartItemId);
    notifyListeners();

    try {
      await cartService.updateItem(cartItemId: cartItemId, quantity: quantity);
      _cart = await cartService.getCart();
      _errorMessage = null;
    } finally {
      _busyItemIds.remove(cartItemId);
      notifyListeners();
    }
  }

  Future<void> removeItem(int cartItemId) async {
    if (_busyItemIds.contains(cartItemId)) return;

    _busyItemIds.add(cartItemId);
    notifyListeners();

    try {
      await cartService.removeItem(cartItemId);
      _cart = await cartService.getCart();
      _errorMessage = null;
    } finally {
      _busyItemIds.remove(cartItemId);
      notifyListeners();
    }
  }

  Future<void> clearCart() async {
    if (_isClearing) return;

    _isClearing = true;
    notifyListeners();

    try {
      await cartService.clearCart();
      _cart = const Cart.empty();
      _errorMessage = null;
    } finally {
      _isClearing = false;
      notifyListeners();
    }
  }
}
