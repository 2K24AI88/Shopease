import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/cart_item.dart';
import '../models/order.dart';
import 'cart_service.dart';
import 'storage_service.dart';

/// Holds the order history, newest order first.
class OrderService extends ChangeNotifier {
  OrderService._();

  static final OrderService instance = OrderService._();

  final List<Order> _orders = [];

  List<Order> get orders => List.unmodifiable(_orders);

  int get count => _orders.length;

  void load() {
    _orders
      ..clear()
      ..addAll(StorageService.instance.loadOrders());
    notifyListeners();
  }

  /// Creates an order from [items], saves it and returns it.
  Order placeOrder({
    required List<CartItem> items,
    required String name,
    required String phone,
    required String address,
  }) {
    final double subtotal =
        items.fold(0.0, (sum, item) => sum + item.total);

    final Order order = Order(
      id: _generateId(),
      date: DateTime.now(),
      lines: items.map(OrderLine.fromCartItem).toList(),
      subtotal: subtotal,
      deliveryFee: CartService.deliveryFeeFor(subtotal),
      customerName: name.trim(),
      phone: phone.trim(),
      address: address.trim(),
    );

    _orders.insert(0, order);
    _commit();
    return order;
  }

  /// Demo helper: moves an order to its next status.
  void advanceStatus(Order order) {
    if (order.status.isFinal) return;
    order.status = order.status.next;
    _commit();
  }

  void clear() {
    if (_orders.isEmpty) return;
    _orders.clear();
    _commit();
  }

  /// Builds an id like "SE-20261102-4821" (date + random number) and makes
  /// sure it has not been used before.
  String _generateId() {
    final Random random = Random();
    final DateTime now = DateTime.now();
    final String datePart = '${now.year}'
        '${now.month.toString().padLeft(2, '0')}'
        '${now.day.toString().padLeft(2, '0')}';

    String id;
    do {
      id = 'SE-$datePart-${1000 + random.nextInt(9000)}';
    } while (_orders.any((order) => order.id == id));
    return id;
  }

  void _commit() {
    StorageService.instance.saveOrders(List<Order>.from(_orders));
    notifyListeners();
  }
}
