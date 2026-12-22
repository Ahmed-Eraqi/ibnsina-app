import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import '../models/admin_models.dart';
import '../models/category.dart';
import '../models/paged_result.dart';
import '../models/product.dart';
import '../models/user.dart';

/// Calls all Admin-only endpoints (/api/admin/*, /api/Products writes, /api/Users).
class AdminService {
  AdminService(this._apiClient);

  final ApiClient _apiClient;

  // --- Dashboard Summary ---

  Future<AdminSummary> getSummary() {
    return _apiClient.run(() async {
      final response = await _apiClient.dio.get<Map<String, dynamic>>(
        '/api/admin/summary',
      );
      return AdminSummary.fromJson(_requireMap(response.data));
    });
  }

  // --- Admin Orders ---

  Future<PagedResult<AdminOrderSummary>> getOrders({
    String? status,
    int page = 1,
    int pageSize = 20,
  }) {
    final query = <String, dynamic>{
      'page': page,
      'pageSize': pageSize,
    };
    if (status != null && status.trim().isNotEmpty) {
      query['status'] = status.trim();
    }

    return _apiClient.run(() async {
      final response = await _apiClient.dio.get<Map<String, dynamic>>(
        '/api/admin/orders',
        queryParameters: query,
      );
      return PagedResult.fromJson(
        _requireMap(response.data),
        AdminOrderSummary.fromJson,
      );
    });
  }

  Future<AdminOrderDetail> getOrderById(int orderId) {
    return _apiClient.run(() async {
      final response = await _apiClient.dio.get<Map<String, dynamic>>(
        '/api/admin/orders/$orderId',
      );
      return AdminOrderDetail.fromJson(_requireMap(response.data));
    });
  }

  Future<AdminOrderDetail> updateOrderStatus(int orderId, String status) {
    return _apiClient.run(() async {
      final response = await _apiClient.dio.put<Map<String, dynamic>>(
        '/api/admin/orders/$orderId/status',
        data: {'status': status},
      );
      return AdminOrderDetail.fromJson(_requireMap(response.data));
    });
  }

  Future<AdminOrderDetail> cancelOrder(int orderId) {
    return _apiClient.run(() async {
      final response = await _apiClient.dio.post<Map<String, dynamic>>(
        '/api/admin/orders/$orderId/cancel',
      );
      return AdminOrderDetail.fromJson(_requireMap(response.data));
    });
  }

  // --- Admin Products & Inventory ---

  Future<PagedResult<AdminProduct>> getProducts({
    String? search,
    int? categoryId,
    bool? isActive,
    int page = 1,
    int pageSize = 20,
  }) {
    final query = <String, dynamic>{
      'page': page,
      'pageSize': pageSize,
    };
    final trimmedSearch = search?.trim();
    if (trimmedSearch != null && trimmedSearch.isNotEmpty) {
      query['search'] = trimmedSearch;
    }
    if (categoryId != null) {
      query['categoryId'] = categoryId;
    }
    if (isActive != null) {
      query['isActive'] = isActive;
    }

    return _apiClient.run(() async {
      final response = await _apiClient.dio.get<Map<String, dynamic>>(
        '/api/admin/products',
        queryParameters: query,
      );
      return PagedResult.fromJson(
        _requireMap(response.data),
        AdminProduct.fromJson,
      );
    });
  }

  Future<List<AdminProduct>> getLowStock() {
    return _apiClient.run(() async {
      final response = await _apiClient.dio.get<List<dynamic>>(
        '/api/admin/products/low-stock',
      );
      final data = response.data ?? const [];
      return data
          .whereType<Map<String, dynamic>>()
          .map(AdminProduct.fromJson)
          .toList();
    });
  }

  Future<Product> createProduct({
    required String name,
    String? description,
    required double price,
    double? discountPrice,
    required int stock,
    required int categoryId,
    String? imageUrl,
  }) {
    final trimmedDesc = description?.trim();
    final trimmedImage = imageUrl?.trim();

    return _apiClient.run(() async {
      final response = await _apiClient.dio.post<Map<String, dynamic>>(
        '/api/Products',
        data: {
          'name': name.trim(),
          'description':
              (trimmedDesc == null || trimmedDesc.isEmpty) ? null : trimmedDesc,
          'price': price,
          'discountPrice': discountPrice,
          'stock': stock,
          'categoryId': categoryId,
          'imageUrl': (trimmedImage == null || trimmedImage.isEmpty)
              ? null
              : trimmedImage,
        },
      );
      return Product.fromJson(_requireMap(response.data));
    });
  }

  Future<Product> updateProduct({
    required int productId,
    required String name,
    String? description,
    required double price,
    double? discountPrice,
    required int categoryId,
    String? imageUrl,
  }) {
    final trimmedDesc = description?.trim();
    final trimmedImage = imageUrl?.trim();

    return _apiClient.run(() async {
      final response = await _apiClient.dio.put<Map<String, dynamic>>(
        '/api/Products/$productId',
        data: {
          'name': name.trim(),
          'description':
              (trimmedDesc == null || trimmedDesc.isEmpty) ? null : trimmedDesc,
          'price': price,
          'discountPrice': discountPrice,
          'categoryId': categoryId,
          'imageUrl': (trimmedImage == null || trimmedImage.isEmpty)
              ? null
              : trimmedImage,
        },
      );
      return Product.fromJson(_requireMap(response.data));
    });
  }

  Future<Product> updateStock(int productId, int stock) {
    return _apiClient.run(() async {
      final response = await _apiClient.dio.put<Map<String, dynamic>>(
        '/api/admin/products/$productId/stock',
        data: {'stock': stock},
      );
      return Product.fromJson(_requireMap(response.data));
    });
  }

  Future<AdminProduct> updateVisibility(int productId, bool isActive) {
    return _apiClient.run(() async {
      final response = await _apiClient.dio.put<Map<String, dynamic>>(
        '/api/admin/products/$productId/visibility',
        data: {'isActive': isActive},
      );
      return AdminProduct.fromJson(_requireMap(response.data));
    });
  }

  // --- Admin Categories ---

  Future<Category> createCategory({
    required String name,
    String? description,
  }) {
    final trimmedDesc = description?.trim();
    return _apiClient.run(() async {
      final response = await _apiClient.dio.post<Map<String, dynamic>>(
        '/api/Categories',
        data: {
          'name': name.trim(),
          'description':
              (trimmedDesc == null || trimmedDesc.isEmpty) ? null : trimmedDesc,
        },
      );
      return Category.fromJson(_requireMap(response.data));
    });
  }

  Future<Category> updateCategory(
    int categoryId, {
    required String name,
    String? description,
  }) {
    final trimmedDesc = description?.trim();
    return _apiClient.run(() async {
      final response = await _apiClient.dio.put<Map<String, dynamic>>(
        '/api/Categories/$categoryId',
        data: {
          'name': name.trim(),
          'description':
              (trimmedDesc == null || trimmedDesc.isEmpty) ? null : trimmedDesc,
        },
      );
      return Category.fromJson(_requireMap(response.data));
    });
  }

  Future<void> deleteCategory(int categoryId) {
    return _apiClient.run(() async {
      await _apiClient.dio.delete<void>('/api/Categories/$categoryId');
    });
  }

  // --- Admin Users ---

  Future<List<User>> getUsers() {
    return _apiClient.run(() async {
      final response = await _apiClient.dio.get<List<dynamic>>('/api/Users');
      final data = response.data ?? const [];
      return data
          .whereType<Map<String, dynamic>>()
          .map(User.fromJson)
          .toList();
    });
  }

  Future<User> updateUserRole(int userId, String role) {
    return _apiClient.run(() async {
      final response = await _apiClient.dio.put<Map<String, dynamic>>(
        '/api/Users/$userId/role',
        data: {'role': role},
      );
      return User.fromJson(_requireMap(response.data));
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
