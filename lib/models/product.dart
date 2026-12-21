import '../core/config/api_config.dart';

/// Matches backend ProductListItemDto and ProductDetailDto.
/// [description] is null on list items and populated on GET /api/Products/{id}.
class Product {
  const Product({
    required this.id,
    required this.name,
    this.description,
    required this.price,
    required this.stock,
    required this.category,
    required this.categoryId,
    this.imageUrl,
    required this.stockStatus,
  });

  final int id;
  final String name;
  final String? description;
  final double price;
  final int stock;
  final String category;
  final int categoryId;
  final String? imageUrl;
  final String stockStatus;

  bool get isOutOfStock => stockStatus == 'OutOfStock' || stock <= 0;
  bool get isLowStock => stockStatus == 'Low';
  String? get resolvedImageUrl => ApiConfig.resolveImageUrl(imageUrl);

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: (json['id'] as num).toInt(),
      name: (json['name'] as String?) ?? '',
      description: json['description'] as String?,
      price: (json['price'] as num?)?.toDouble() ?? 0,
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      category: (json['category'] as String?) ?? '',
      categoryId: (json['categoryId'] as num?)?.toInt() ?? 0,
      imageUrl: json['imageUrl'] as String?,
      stockStatus: (json['stockStatus'] as String?) ?? 'InStock',
    );
  }
}
