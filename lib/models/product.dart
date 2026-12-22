import '../core/config/api_config.dart';

/// Matches backend ProductListItemDto and ProductDetailDto.
/// [description] is null on list items and populated on GET /api/Products/{id}.
/// When discounted, [price] is the effective sale price and [originalPrice] /
/// [discountPercent] carry the original price and integer discount percentage.
class Product {
  const Product({
    required this.id,
    required this.name,
    this.description,
    required this.price,
    this.originalPrice,
    this.discountPercent,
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
  final double? originalPrice;
  final int? discountPercent;
  final int stock;
  final String category;
  final int categoryId;
  final String? imageUrl;
  final String stockStatus;

  bool get isOutOfStock => stockStatus == 'OutOfStock' || stock <= 0;
  bool get isLowStock => stockStatus == 'Low';
  bool get hasDiscount =>
      discountPercent != null &&
      discountPercent! > 0 &&
      originalPrice != null &&
      originalPrice! > price;
  String? get resolvedImageUrl => ApiConfig.resolveImageUrl(imageUrl);

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: (json['id'] as num).toInt(),
      name: (json['name'] as String?) ?? '',
      description: json['description'] as String?,
      price: (json['price'] as num?)?.toDouble() ?? 0,
      originalPrice: (json['originalPrice'] as num?)?.toDouble(),
      discountPercent: (json['discountPercent'] as num?)?.toInt(),
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      category: (json['category'] as String?) ?? '',
      categoryId: (json['categoryId'] as num?)?.toInt() ?? 0,
      imageUrl: json['imageUrl'] as String?,
      stockStatus: (json['stockStatus'] as String?) ?? 'InStock',
    );
  }
}
