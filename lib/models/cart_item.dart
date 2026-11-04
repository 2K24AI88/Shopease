import 'product.dart';

/// A product inside the cart together with the chosen quantity.
class CartItem {
  CartItem({required this.product, this.quantity = 1});

  final Product product;
  int quantity;

  /// Price of this line: unit price x quantity.
  double get total => product.price * quantity;
}
