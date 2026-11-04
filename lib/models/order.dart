import 'cart_item.dart';

/// The steps an order goes through.
enum OrderStatus {
  pending('Pending'),
  processing('Processing'),
  delivered('Delivered');

  const OrderStatus(this.label);

  final String label;

  bool get isFinal => this == OrderStatus.delivered;

  OrderStatus get next {
    if (this == OrderStatus.pending) return OrderStatus.processing;
    return OrderStatus.delivered;
  }
}

/// A snapshot of one purchased product. The name and price are copied, so an
/// old order never changes even if the shop changes later.
class OrderLine {
  const OrderLine({
    required this.productId,
    required this.name,
    required this.imageUrl,
    required this.price,
    required this.quantity,
  });

  final int productId;
  final String name;
  final String imageUrl;
  final double price;
  final int quantity;

  double get total => price * quantity;

  factory OrderLine.fromCartItem(CartItem item) {
    return OrderLine(
      productId: item.product.id,
      name: item.product.name,
      imageUrl: item.product.imageUrl,
      price: item.product.price,
      quantity: item.quantity,
    );
  }

  Map<String, dynamic> toJson() => {
        'productId': productId,
        'name': name,
        'imageUrl': imageUrl,
        'price': price,
        'quantity': quantity,
      };

  factory OrderLine.fromJson(Map<String, dynamic> json) {
    return OrderLine(
      productId: json['productId'] as int,
      name: json['name'] as String,
      imageUrl: json['imageUrl'] as String,
      price: (json['price'] as num).toDouble(),
      quantity: json['quantity'] as int,
    );
  }
}

/// A placed order.
class Order {
  Order({
    required this.id,
    required this.date,
    required this.lines,
    required this.subtotal,
    required this.deliveryFee,
    required this.customerName,
    required this.phone,
    required this.address,
    this.paymentMethod = 'Cash on Delivery',
    this.status = OrderStatus.pending,
  });

  final String id;
  final DateTime date;
  final List<OrderLine> lines;
  final double subtotal;
  final double deliveryFee;
  final String customerName;
  final String phone;
  final String address;
  final String paymentMethod;
  OrderStatus status;

  double get total => subtotal + deliveryFee;

  int get itemCount => lines.fold(0, (sum, line) => sum + line.quantity);

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'lines': lines.map((line) => line.toJson()).toList(),
        'subtotal': subtotal,
        'deliveryFee': deliveryFee,
        'customerName': customerName,
        'phone': phone,
        'address': address,
        'paymentMethod': paymentMethod,
        'status': status.name,
      };

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'] as String,
      date: DateTime.parse(json['date'] as String),
      lines: (json['lines'] as List<dynamic>)
          .map((line) => OrderLine.fromJson(line as Map<String, dynamic>))
          .toList(),
      subtotal: (json['subtotal'] as num).toDouble(),
      deliveryFee: (json['deliveryFee'] as num).toDouble(),
      customerName: json['customerName'] as String,
      phone: json['phone'] as String,
      address: json['address'] as String,
      paymentMethod: json['paymentMethod'] as String,
      status: OrderStatus.values.firstWhere(
        (s) => s.name == json['status'],
        orElse: () => OrderStatus.pending,
      ),
    );
  }
}
