import '../core/config/api_config.dart';
import 'order.dart';

/// Matches backend Application.DTOs.OrderStatusCountsDto.
class OrderStatusCounts {
  const OrderStatusCounts({
    required this.pending,
    required this.shipped,
    required this.delivered,
    required this.cancelled,
  });

  final int pending;
  final int shipped;
  final int delivered;
  final int cancelled;

  factory OrderStatusCounts.fromJson(Map<String, dynamic> json) {
    return OrderStatusCounts(
      pending: (json['pending'] as num?)?.toInt() ?? 0,
      shipped: (json['shipped'] as num?)?.toInt() ?? 0,
      delivered: (json['delivered'] as num?)?.toInt() ?? 0,
      cancelled: (json['cancelled'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Matches backend Application.DTOs.AdminOrderSummaryDto.
class AdminOrderSummary {
  const AdminOrderSummary({
    required this.id,
    required this.orderNumber,
    required this.orderDate,
    required this.status,
    required this.totalAmount,
    required this.itemCount,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.customerName,
    required this.customerEmail,
    this.customerPhone,
  });

  final int id;
  final String orderNumber;
  final DateTime orderDate;
  final String status;
  final double totalAmount;
  final int itemCount;
  final String paymentMethod;
  final String paymentStatus;
  final String customerName;
  final String customerEmail;
  final String? customerPhone;

  factory AdminOrderSummary.fromJson(Map<String, dynamic> json) {
    final rawDate = json['orderDate'] as String?;

    return AdminOrderSummary(
      id: (json['id'] as num).toInt(),
      orderNumber: (json['orderNumber'] as String?) ?? '',
      orderDate: rawDate != null
          ? DateTime.parse(rawDate)
          : DateTime.now().toUtc(),
      status: (json['status'] as String?) ?? 'Pending',
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0,
      itemCount: (json['itemCount'] as num?)?.toInt() ?? 0,
      paymentMethod:
          (json['paymentMethod'] as String?) ?? PaymentMethods.cashOnDelivery,
      paymentStatus: (json['paymentStatus'] as String?) ?? 'Unpaid',
      customerName: (json['customerName'] as String?) ?? '',
      customerEmail: (json['customerEmail'] as String?) ?? '',
      customerPhone: json['customerPhone'] as String?,
    );
  }
}

/// Matches backend Application.DTOs.AdminOrderDto.
class AdminOrderDetail {
  const AdminOrderDetail({
    required this.id,
    required this.orderNumber,
    required this.orderDate,
    required this.status,
    required this.totalAmount,
    required this.shippingAddress,
    this.contactPhone,
    required this.paymentMethod,
    required this.paymentStatus,
    this.paymentReference,
    required this.customerName,
    required this.customerEmail,
    this.customerPhone,
    required this.items,
  });

  final int id;
  final String orderNumber;
  final DateTime orderDate;
  final String status;
  final double totalAmount;
  final String shippingAddress;
  final String? contactPhone;
  final String paymentMethod;
  final String paymentStatus;
  final String? paymentReference;
  final String customerName;
  final String customerEmail;
  final String? customerPhone;
  final List<OrderItem> items;

  bool get isPending => status == 'Pending';
  bool get isShipped => status == 'Shipped';
  bool get isPaid => paymentStatus == 'Paid';

  /// True when an admin cannot advance Pending -> Shipped because a Card order is still Unpaid.
  bool get isBlockedFromShipping =>
      isPending && paymentMethod == PaymentMethods.card && !isPaid;

  /// Next forward-only status allowed for admins, or null if Delivered/Cancelled.
  String? get nextStatus {
    if (isPending) return 'Shipped';
    if (isShipped) return 'Delivered';
    return null;
  }

  factory AdminOrderDetail.fromJson(Map<String, dynamic> json) {
    final rawDate = json['orderDate'] as String?;
    final rawItems = json['items'] as List<dynamic>? ?? const [];

    return AdminOrderDetail(
      id: (json['id'] as num).toInt(),
      orderNumber: (json['orderNumber'] as String?) ?? '',
      orderDate: rawDate != null
          ? DateTime.parse(rawDate)
          : DateTime.now().toUtc(),
      status: (json['status'] as String?) ?? 'Pending',
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0,
      shippingAddress: (json['shippingAddress'] as String?) ?? '',
      contactPhone: json['contactPhone'] as String?,
      paymentMethod:
          (json['paymentMethod'] as String?) ?? PaymentMethods.cashOnDelivery,
      paymentStatus: (json['paymentStatus'] as String?) ?? 'Unpaid',
      paymentReference: json['paymentReference'] as String?,
      customerName: (json['customerName'] as String?) ?? '',
      customerEmail: (json['customerEmail'] as String?) ?? '',
      customerPhone: json['customerPhone'] as String?,
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(OrderItem.fromJson)
          .toList(),
    );
  }
}

/// Matches backend Application.DTOs.AdminSummaryDto.
class AdminSummary {
  const AdminSummary({
    required this.pendingOrders,
    required this.lowStockCount,
    required this.outOfStockCount,
    required this.totalSales,
    required this.customerCount,
    required this.ordersByStatus,
    required this.recentOrders,
  });

  final int pendingOrders;
  final int lowStockCount;
  final int outOfStockCount;
  final double totalSales;
  final int customerCount;
  final OrderStatusCounts ordersByStatus;
  final List<AdminOrderSummary> recentOrders;

  factory AdminSummary.fromJson(Map<String, dynamic> json) {
    final rawRecent = json['recentOrders'] as List<dynamic>? ?? const [];
    final rawStatus =
        json['ordersByStatus'] as Map<String, dynamic>? ?? const {};

    return AdminSummary(
      pendingOrders: (json['pendingOrders'] as num?)?.toInt() ?? 0,
      lowStockCount: (json['lowStockCount'] as num?)?.toInt() ?? 0,
      outOfStockCount: (json['outOfStockCount'] as num?)?.toInt() ?? 0,
      totalSales: (json['totalSales'] as num?)?.toDouble() ?? 0,
      customerCount: (json['customerCount'] as num?)?.toInt() ?? 0,
      ordersByStatus: OrderStatusCounts.fromJson(rawStatus),
      recentOrders: rawRecent
          .whereType<Map<String, dynamic>>()
          .map(AdminOrderSummary.fromJson)
          .toList(),
    );
  }
}

/// Matches backend Application.DTOs.AdminProductDto.
/// Note: [price] is the effective sale price and [originalPrice] is the regular price
/// when discounted. Use [regularPrice] and [discountPrice] when prefilling the Edit form.
class AdminProduct {
  const AdminProduct({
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
    required this.isActive,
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
  final bool isActive;

  bool get hasDiscount =>
      discountPercent != null &&
      discountPercent! > 0 &&
      originalPrice != null &&
      originalPrice! > price;

  /// Regular list price for the Edit Product form.
  double get regularPrice => originalPrice ?? price;

  /// Optional sale price for the Edit Product form (null when not discounted).
  double? get discountPrice => originalPrice != null ? price : null;

  String? get resolvedImageUrl => ApiConfig.resolveImageUrl(imageUrl);

  factory AdminProduct.fromJson(Map<String, dynamic> json) {
    return AdminProduct(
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
      isActive: (json['isActive'] as bool?) ?? true,
    );
  }
}
