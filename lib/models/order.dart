class OrderItem {
  final int productId;
  final String productTitle;
  final int quantity;
  final double price;
  final double total;

  OrderItem({
    required this.productId,
    required this.productTitle,
    required this.quantity,
    required this.price,
    required this.total,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      productId: json['product_id'] as int,
      productTitle: json['product_title'] as String,
      quantity: json['quantity'] as int,
      price: (json['price'] as num).toDouble(),
      total: (json['total'] as num).toDouble(),
    );
  }
}

class Order {
  final int id;
  final String? userId;
  final String customerName;
  final String customerPhone;
  final String customerAddress;
  final double totalAmount;
  final String paymentMethod;
  final String status;
  final List<OrderItem> items;
  final String createdAt;

  Order({
    required this.id,
    this.userId,
    required this.customerName,
    required this.customerPhone,
    required this.customerAddress,
    required this.totalAmount,
    required this.paymentMethod,
    required this.status,
    required this.items,
    required this.createdAt,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'] as int,
      userId: json['user_id'] as String?,
      customerName: json['customer_name'] as String,
      customerPhone: json['customer_phone'] as String,
      customerAddress: json['customer_address'] as String,
      totalAmount: (json['total_amount'] as num).toDouble(),
      paymentMethod: json['payment_method'] as String,
      status: json['status'] as String,
      items: (json['items'] as List)
          .map((item) => OrderItem.fromJson(item))
          .toList(),
      createdAt: json['created_at'] as String,
    );
  }
}