import '../core/config/api_config.dart';

/// Matches backend Application.DTOs.CartItemDto.
class CartItem {
  const CartItem({
    required this.id,
    required this.productId,
    required this.productName,
    required this.unitPrice,
    required this.quantity,
    required this.lineTotal,
    this.imageUrl,
    required this.stock,
    required this.isAvailable,
  });

  final int id;
  final int productId;
  final String productName;
  final double unitPrice;
  final int quantity;
  final double lineTotal;
  final String? imageUrl;
  final int stock;
  final bool isAvailable;

  /// True when the product is still active/in-stock, but stock dropped below cart quantity.
  bool get exceedsStock => isAvailable && quantity > stock;

  String? get resolvedImageUrl => ApiConfig.resolveImageUrl(imageUrl);

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      id: (json['id'] as num).toInt(),
      productId: (json['productId'] as num).toInt(),
      productName: (json['productName'] as String?) ?? '',
      unitPrice: (json['unitPrice'] as num?)?.toDouble() ?? 0,
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      lineTotal: (json['lineTotal'] as num?)?.toDouble() ?? 0,
      imageUrl: json['imageUrl'] as String?,
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      isAvailable: (json['isAvailable'] as bool?) ?? false,
    );
  }
}

/// Matches backend Application.DTOs.CartDto:
/// { items, totalAmount, itemCount, canCheckout }.
class Cart {
  const Cart({
    required this.items,
    required this.totalAmount,
    required this.itemCount,
    required this.canCheckout,
  });

  const Cart.empty()
      : items = const [],
        totalAmount = 0,
        itemCount = 0,
        canCheckout = false;

  final List<CartItem> items;
  final double totalAmount;
  final int itemCount;
  final bool canCheckout;

  bool get isEmpty => items.isEmpty;
  bool get hasUnavailableItems => items.any((item) => !item.isAvailable);
  bool get hasStockIssues => items.any((item) => item.exceedsStock);

  factory Cart.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>? ?? const [];

    return Cart(
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(CartItem.fromJson)
          .toList(),
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0,
      itemCount: (json['itemCount'] as num?)?.toInt() ?? 0,
      canCheckout: (json['canCheckout'] as bool?) ?? false,
    );
  }
}
