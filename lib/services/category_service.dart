import '../core/network/api_client.dart';
import '../models/category.dart';

/// Fetches product categories from GET /api/Categories.
class CategoryService {
  CategoryService(this._apiClient);

  final ApiClient _apiClient;

  Future<List<Category>> getAll() {
    return _apiClient.run(() async {
      final response = await _apiClient.dio.get<List<dynamic>>(
        '/api/Categories',
      );
      final data = response.data ?? const [];

      return data
          .whereType<Map<String, dynamic>>()
          .map(Category.fromJson)
          .toList();
    });
  }
}
