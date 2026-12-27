import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import '../models/paged_result.dart';
import '../models/product.dart';
import '../models/promo_banner.dart';

/// Calls public GET /api/Products, GET /api/Products/{id}, and GET /api/Banners.
class ProductService {
  ProductService(this._apiClient);

  final ApiClient _apiClient;

  Future<PagedResult<Product>> getProducts({
    String? search,
    int? categoryId,
    int page = 1,
    int pageSize = 20,
  }) {
    final queryParameters = <String, dynamic>{
      'page': page,
      'pageSize': pageSize,
    };

    final trimmedSearch = search?.trim();
    if (trimmedSearch != null && trimmedSearch.isNotEmpty) {
      queryParameters['search'] = trimmedSearch;
    }

    if (categoryId != null) {
      queryParameters['categoryId'] = categoryId;
    }

    return _apiClient.run(() async {
      final response = await _apiClient.dio.get<Map<String, dynamic>>(
        '/api/Products',
        queryParameters: queryParameters,
      );

      final data = response.data;
      if (data == null) {
        throw const ApiException(
          message: 'Unexpected empty response from the server.',
        );
      }

      return PagedResult.fromJson(data, Product.fromJson);
    });
  }

  Future<Product> getById(int id) {
    return _apiClient.run(() async {
      final response = await _apiClient.dio.get<Map<String, dynamic>>(
        '/api/Products/$id',
      );

      final data = response.data;
      if (data == null) {
        throw const ApiException(
          message: 'Unexpected empty response from the server.',
        );
      }

      return Product.fromJson(data);
    });
  }

  /// Loads active home banners ordered by SortOrder from public GET /api/Banners.
  Future<List<PromoBanner>> getActiveBanners() {
    return _apiClient.run(() async {
      final response = await _apiClient.dio.get<List<dynamic>>('/api/Banners');
      final data = response.data ?? const [];
      return data
          .whereType<Map<String, dynamic>>()
          .map(PromoBanner.fromJson)
          .toList();
    });
  }
}
