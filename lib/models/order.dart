/// Matches backend PaymentMethods & PaymentStatuses constants.
class PaymentMethods {
  PaymentMethods._();

  static const String cashOnDelivery = 'CashOnDelivery';
  static const String card = 'Card';

  static String label(String method) {
    return method == card ? 'Card' : 'Cash on delivery';
  }
}

/// Matches backend Application.DTOs.OrderItemDto.
class OrderItem {
  const OrderItem({
    required this.productId,
    required this.productName,
    required this.unitPrice,
    required this.quantity,
    required this.subtotal,
  });

  final int productId;
  final String productName;
  final double unitPrice;
  final int quantity;
  final double subtotal;

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      productId: (json['productId'] as num).toInt(),
      productName: (json['productName'] as String?) ?? '',
      unitPrice: (json['unitPrice'] as num?)?.toDouble() ?? 0,
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0,
    );
  }
}

/// Matches backend Application.DTOs.OrderSummaryDto.
class OrderSummary {
  const OrderSummary({
    required this.id,
    required this.orderNumber,
    required this.orderDate,
    required this.status,
    required this.totalAmount,
    required this.itemCount,
    required this.paymentMethod,
    required this.paymentStatus,
  });

  final int id;
  final String orderNumber;
  final DateTime orderDate;
  final String status;
  final double totalAmount;
  final int itemCount;
  final String paymentMethod;
  final String paymentStatus;

  factory OrderSummary.fromJson(Map<String, dynamic> json) {
    final rawDate = json['orderDate'] as String?;

    return OrderSummary(
      id: (json['id'] as num).toInt(),
      orderNumber: (json['orderNumber'] as String?) ?? '',
      orderDate: rawDate != null ? DateTime.parse(rawDate) : DateTime.now().toUtc(),
      status: (json['status'] as String?) ?? 'Pending',
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0,
      itemCount: (json['itemCount'] as num?)?.toInt() ?? 0,
      paymentMethod:
          (json['paymentMethod'] as String?) ?? PaymentMethods.cashOnDelivery,
      paymentStatus: (json['paymentStatus'] as String?) ?? 'Unpaid',
    );
  }
}

/// Matches backend Application.DTOs.OrderDto.
class OrderDetail {
  const OrderDetail({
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
  final List<OrderItem> items;

  bool get isPending => status == 'Pending';
  bool get isPaid => paymentStatus == 'Paid';
  bool get canPayNow =>
      status == 'Pending' &&
      paymentMethod == PaymentMethods.card &&
      paymentStatus == 'Unpaid';

  OrderSummary toSummary() {
    return OrderSummary(
      id: id,
      orderNumber: orderNumber,
      orderDate: orderDate,
      status: status,
      totalAmount: totalAmount,
      itemCount: items.length,
      paymentMethod: paymentMethod,
      paymentStatus: paymentStatus,
    );
  }

  factory OrderDetail.fromJson(Map<String, dynamic> json) {
    final rawDate = json['orderDate'] as String?;
    final rawItems = json['items'] as List<dynamic>? ?? const [];

    return OrderDetail(
      id: (json['id'] as num).toInt(),
      orderNumber: (json['orderNumber'] as String?) ?? '',
      orderDate: rawDate != null ? DateTime.parse(rawDate) : DateTime.now().toUtc(),
      status: (json['status'] as String?) ?? 'Pending',
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0,
      shippingAddress: (json['shippingAddress'] as String?) ?? '',
      contactPhone: json['contactPhone'] as String?,
      paymentMethod:
          (json['paymentMethod'] as String?) ?? PaymentMethods.cashOnDelivery,
      paymentStatus: (json['paymentStatus'] as String?) ?? 'Unpaid',
      paymentReference: json['paymentReference'] as String?,
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(OrderItem.fromJson)
          .toList(),
    );
  }
}
