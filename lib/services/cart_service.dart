import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import '../models/cart.dart';

/// Calls authenticated /api/Cart endpoints.
class CartService {
  CartService(this._apiClient);

  final ApiClient _apiClient;

  Future<Cart> getCart() {
    return _apiClient.run(() async {
      final response = await _apiClient.dio.get<Map<String, dynamic>>(
        '/api/Cart',
      );
      final data = response.data;
      if (data == null) {
        throw const ApiException(
          message: 'Unexpected empty response from the server.',
        );
      }
      return Cart.fromJson(data);
    });
  }

  Future<CartItem> addItem({
    required int productId,
    required int quantity,
  }) {
    return _apiClient.run(() async {
      final response = await _apiClient.dio.post<Map<String, dynamic>>(
        '/api/Cart',
        data: {
          'productId': productId,
          'quantity': quantity,
        },
      );
      final data = response.data;
      if (data == null) {
        throw const ApiException(
          message: 'Unexpected empty response from the server.',
        );
      }
      return CartItem.fromJson(data);
    });
  }

  Future<CartItem> updateItem({
    required int cartItemId,
    required int quantity,
  }) {
    return _apiClient.run(() async {
      final response = await _apiClient.dio.put<Map<String, dynamic>>(
        '/api/Cart/$cartItemId',
        data: {'quantity': quantity},
      );
      final data = response.data;
      if (data == null) {
        throw const ApiException(
          message: 'Unexpected empty response from the server.',
        );
      }
      return CartItem.fromJson(data);
    });
  }

  Future<void> removeItem(int cartItemId) {
    return _apiClient.run(() async {
      await _apiClient.dio.delete<void>('/api/Cart/$cartItemId');
    });
  }

  Future<void> clearCart() {
    return _apiClient.run(() async {
      await _apiClient.dio.delete<void>('/api/Cart');
    });
  }
}
