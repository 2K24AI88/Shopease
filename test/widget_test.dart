// Unit tests for the shopping logic of ShopEase.
// Run them with:  flutter test
//
// NOTE: this file imports the app as "package:shopease/...". If your Flutter
// project has a different name (the "name:" line in pubspec.yaml), replace
// "shopease" below with that name.

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopease/data/sample_products.dart';
import 'package:shopease/models/cart_item.dart';
import 'package:shopease/models/order.dart';
import 'package:shopease/models/product.dart';
import 'package:shopease/services/auth_service.dart';
import 'package:shopease/services/cart_service.dart';
import 'package:shopease/services/order_service.dart';
import 'package:shopease/services/storage_service.dart';
import 'package:shopease/services/wishlist_service.dart';

void main() {
  // Every test starts with empty phone storage and empty services.
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await StorageService.instance.init();
    // Loads the (empty) accounts, then the cart, wishlist and orders.
    AuthService.instance.load();
  });

  // Two cheap products (total under the free-delivery limit) and one
  // expensive product, taken from the sample catalogue.
  final Product cheap1 = findProductById(4)!; // Red Lipstick
  final Product cheap2 = findProductById(3)!; // Powder Canister
  final Product expensive = findProductById(123)!; // iPhone 13 Pro

  group('Sample data', () {
    test('has at least 12 products and all six categories', () {
      expect(sampleProducts.length, greaterThanOrEqualTo(12));
      for (final category in ProductCategory.values) {
        expect(productsInCategory(category), isNotEmpty);
      }
    });

    test('every product id is unique', () {
      final ids = sampleProducts.map((p) => p.id).toSet();
      expect(ids.length, sampleProducts.length);
    });
  });

  group('Cart', () {
    test('starts empty', () {
      expect(CartService.instance.isEmpty, isTrue);
      expect(CartService.instance.totalQuantity, 0);
      expect(CartService.instance.total, 0);
    });

    test('adding the same product twice increases its quantity', () {
      CartService.instance.add(cheap1);
      CartService.instance.add(cheap1);

      expect(CartService.instance.items.length, 1);
      expect(CartService.instance.quantityOf(cheap1), 2);
      expect(CartService.instance.totalQuantity, 2);
    });

    test('subtotal, delivery fee and total are calculated correctly', () {
      CartService.instance.add(cheap1, quantity: 2);
      CartService.instance.add(cheap2);

      final double expectedSubtotal = cheap1.price * 2 + cheap2.price;
      expect(CartService.instance.subtotal, closeTo(expectedSubtotal, 0.001));
      // Under the free-delivery limit, so the flat fee applies.
      expect(CartService.instance.deliveryFee, CartService.flatDeliveryFee);
      expect(
        CartService.instance.total,
        closeTo(expectedSubtotal + CartService.flatDeliveryFee, 0.001),
      );
    });

    test('delivery is free for big orders', () {
      CartService.instance.add(expensive);
      expect(CartService.instance.deliveryFee, 0);
      expect(CartService.instance.total, closeTo(expensive.price, 0.001));
    });

    test('increase, decrease and remove work', () {
      CartService.instance.add(cheap1);
      final CartItem item = CartService.instance.items.first;

      CartService.instance.increase(item);
      expect(item.quantity, 2);

      CartService.instance.decrease(item);
      expect(item.quantity, 1);

      // Decrease never goes below 1.
      CartService.instance.decrease(item);
      expect(item.quantity, 1);

      CartService.instance.remove(cheap1);
      expect(CartService.instance.isEmpty, isTrue);
    });

    test('cannot add more than the available stock', () {
      final bool added =
          CartService.instance.add(cheap1, quantity: cheap1.stock + 1);
      expect(added, isFalse);
      expect(CartService.instance.isEmpty, isTrue);
    });

    test('cart is restored after the app restarts', () async {
      CartService.instance.add(cheap1, quantity: 3);
      await Future<void>.delayed(Duration.zero);

      // Simulate a restart: forget everything, then load from storage.
      CartService.instance.load();
      expect(CartService.instance.quantityOf(cheap1), 3);
    });
  });

  group('Wishlist', () {
    test('toggle adds and removes a product', () {
      expect(WishlistService.instance.toggle(cheap1), isTrue);
      expect(WishlistService.instance.contains(cheap1), isTrue);
      expect(WishlistService.instance.count, 1);

      expect(WishlistService.instance.toggle(cheap1), isFalse);
      expect(WishlistService.instance.contains(cheap1), isFalse);
      expect(WishlistService.instance.isEmpty, isTrue);
    });

    test('wishlist is restored after the app restarts', () async {
      WishlistService.instance.toggle(cheap2);
      await Future<void>.delayed(Duration.zero);

      WishlistService.instance.load();
      expect(WishlistService.instance.contains(cheap2), isTrue);
    });
  });

  group('Orders', () {
    test('placing an order creates a unique id and correct totals', () {
      final items = [
        CartItem(product: cheap1, quantity: 2),
        CartItem(product: cheap2),
      ];

      final Order first = OrderService.instance.placeOrder(
        items: items,
        name: 'Test User',
        phone: '03001234567',
        address: 'House 1, Street 2, Lahore',
      );
      final Order second = OrderService.instance.placeOrder(
        items: items,
        name: 'Test User',
        phone: '03001234567',
        address: 'House 1, Street 2, Lahore',
      );

      expect(first.id, matches(RegExp(r'^SE-\d{8}-\d{4}$')));
      expect(second.id, isNot(first.id));

      final double subtotal = cheap1.price * 2 + cheap2.price;
      expect(first.subtotal, closeTo(subtotal, 0.001));
      expect(first.total, closeTo(subtotal + first.deliveryFee, 0.001));
      expect(first.status, OrderStatus.pending);
      expect(OrderService.instance.count, 2);
    });

    test('order history is saved and restored', () async {
      OrderService.instance.placeOrder(
        items: [CartItem(product: cheap1)],
        name: 'Test User',
        phone: '03001234567',
        address: 'House 1, Street 2, Lahore',
      );
      await Future<void>.delayed(Duration.zero);

      OrderService.instance.load();
      expect(OrderService.instance.count, 1);
      expect(OrderService.instance.orders.first.lines.first.productId, cheap1.id);
    });

    test('status moves from pending to processing to delivered', () {
      final Order order = OrderService.instance.placeOrder(
        items: [CartItem(product: cheap1)],
        name: 'Test User',
        phone: '03001234567',
        address: 'House 1, Street 2, Lahore',
      );

      OrderService.instance.advanceStatus(order);
      expect(order.status, OrderStatus.processing);

      OrderService.instance.advanceStatus(order);
      expect(order.status, OrderStatus.delivered);

      // Delivered is the last step.
      OrderService.instance.advanceStatus(order);
      expect(order.status, OrderStatus.delivered);
    });
  });

  group('Login', () {
    test('sign up creates an account and logs the user in', () {
      final String? error = AuthService.instance.register(
        name: 'Test User',
        email: 'Test@Example.com',
        phone: '03001234567',
        password: 'secret1',
      );

      expect(error, isNull);
      expect(AuthService.instance.isLoggedIn, isTrue);
      expect(AuthService.instance.currentUser!.email, 'test@example.com');
      expect(AuthService.instance.currentUser!.firstName, 'Test');
      expect(AuthService.instance.currentUser!.initials, 'TU');
    });

    test('the same email cannot sign up twice', () {
      AuthService.instance.register(
        name: 'Test User',
        email: 'test@example.com',
        phone: '03001234567',
        password: 'secret1',
      );
      final String? error = AuthService.instance.register(
        name: 'Other User',
        email: 'TEST@example.com',
        phone: '03007654321',
        password: 'another1',
      );
      expect(error, isNotNull);
    });

    test('login checks the email and the password', () {
      AuthService.instance.register(
        name: 'Test User',
        email: 'test@example.com',
        phone: '03001234567',
        password: 'secret1',
      );
      AuthService.instance.logout();
      expect(AuthService.instance.isLoggedIn, isFalse);

      expect(
        AuthService.instance.login(email: 'nobody@example.com', password: 'x'),
        isNotNull,
      );
      expect(
        AuthService.instance.login(
          email: 'test@example.com',
          password: 'wrong-password',
        ),
        isNotNull,
      );
      expect(AuthService.instance.isLoggedIn, isFalse);

      expect(
        AuthService.instance.login(
          email: ' Test@example.com ',
          password: 'secret1',
        ),
        isNull,
      );
      expect(AuthService.instance.isLoggedIn, isTrue);
    });

    test('the user stays logged in after the app restarts', () async {
      AuthService.instance.register(
        name: 'Test User',
        email: 'test@example.com',
        phone: '03001234567',
        password: 'secret1',
      );
      await Future<void>.delayed(Duration.zero);

      AuthService.instance.load(); // simulate a restart
      expect(AuthService.instance.isLoggedIn, isTrue);
      expect(AuthService.instance.currentUser!.name, 'Test User');
    });

    test('every account has its own cart', () async {
      AuthService.instance.register(
        name: 'User One',
        email: 'one@example.com',
        phone: '03001234567',
        password: 'secret1',
      );
      CartService.instance.add(cheap1, quantity: 2);
      await Future<void>.delayed(Duration.zero);

      AuthService.instance.logout();
      expect(CartService.instance.isEmpty, isTrue);

      AuthService.instance.register(
        name: 'User Two',
        email: 'two@example.com',
        phone: '03007654321',
        password: 'secret2',
      );
      expect(CartService.instance.isEmpty, isTrue);
      AuthService.instance.logout();

      AuthService.instance.login(email: 'one@example.com', password: 'secret1');
      expect(CartService.instance.quantityOf(cheap1), 2);
    });
  });
}
