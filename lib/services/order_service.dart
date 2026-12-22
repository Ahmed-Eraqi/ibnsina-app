import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import '../models/order.dart';

/// Calls authenticated customer /api/Orders endpoints.
/// Card fields are sent directly to POST /api/Orders/{id}/pay and never stored or logged.
class OrderService {
  OrderService(this._apiClient);

  final ApiClient _apiClient;

  Future<OrderDetail> checkout({
    required String shippingAddress,
    required bool saveAddress,
    String? contactPhone,
    required String paymentMethod,
  }) {
    final trimmedPhone = contactPhone?.trim();

    return _apiClient.run(() async {
      final response = await _apiClient.dio.post<Map<String, dynamic>>(
        '/api/Orders',
        data: {
          'shippingAddress': shippingAddress.trim(),
          'saveAddress': saveAddress,
          'contactPhone': (trimmedPhone == null || trimmedPhone.isEmpty)
              ? null
              : trimmedPhone,
          'paymentMethod': paymentMethod,
        },
      );
      return OrderDetail.fromJson(_requireMap(response.data));
    });
  }

  Future<OrderDetail> payOrder({
    required int orderId,
    required String cardHolderName,
    required String cardNumber,
    required String expiry,
    required String cvv,
  }) {
    return _apiClient.run(() async {
      final response = await _apiClient.dio.post<Map<String, dynamic>>(
        '/api/Orders/$orderId/pay',
        data: {
          'cardHolderName': cardHolderName.trim(),
          'cardNumber': cardNumber.trim(),
          'expiry': expiry.trim(),
          'cvv': cvv.trim(),
        },
      );
      return OrderDetail.fromJson(_requireMap(response.data));
    });
  }

  Future<List<OrderSummary>> getMyOrders() {
    return _apiClient.run(() async {
      final response = await _apiClient.dio.get<List<dynamic>>('/api/Orders');
      final data = response.data ?? const [];
      return data
          .whereType<Map<String, dynamic>>()
          .map(OrderSummary.fromJson)
          .toList();
    });
  }

  Future<OrderDetail> getById(int orderId) {
    return _apiClient.run(() async {
      final response = await _apiClient.dio.get<Map<String, dynamic>>(
        '/api/Orders/$orderId',
      );
      return OrderDetail.fromJson(_requireMap(response.data));
    });
  }

  Future<OrderDetail> cancelOrder(int orderId) {
    return _apiClient.run(() async {
      final response = await _apiClient.dio.post<Map<String, dynamic>>(
        '/api/Orders/$orderId/cancel',
      );
      return OrderDetail.fromJson(_requireMap(response.data));
    });
  }

  Map<String, dynamic> _requireMap(Map<String, dynamic>? data) {
    if (data == null) {
      throw const ApiException(
        message: 'Unexpected empty response from the server.',
      );
    }
    return data;
  }
}
