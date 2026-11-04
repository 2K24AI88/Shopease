import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_user.dart';
import '../models/order.dart';

/// Saves and loads the cart, wishlist and orders on the phone
/// (using SharedPreferences, a simple key-value store).
class StorageService {
  StorageService._();

  /// The one and only instance (singleton).
  static final StorageService instance = StorageService._();

  static const String _cartKey = 'shopease_cart';
  static const String _wishlistKey = 'shopease_wishlist';
  static const String _ordersKey = 'shopease_orders';
  static const String _usersKey = 'shopease_users';
  static const String _sessionKey = 'shopease_session';

  SharedPreferences? _prefs;

  /// Email of the logged-in user. The cart, wishlist and orders are saved
  /// separately for every user by adding the email to the storage key.
  String? userEmail;

  String _key(String base) => userEmail == null ? base : '${base}_$userEmail';

  /// Must be called once before the app starts.
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // ---- Cart: product id -> quantity ----

  Map<int, int> loadCart() {
    final String? raw = _prefs?.getString(_key(_cartKey));
    if (raw == null) return {};
    try {
      final Map<String, dynamic> decoded =
          jsonDecode(raw) as Map<String, dynamic>;
      return {
        for (final entry in decoded.entries)
          int.parse(entry.key): entry.value as int,
      };
    } catch (_) {
      return {};
    }
  }

  Future<void> saveCart(Map<int, int> cart) async {
    final Map<String, int> data = {
      for (final entry in cart.entries) entry.key.toString(): entry.value,
    };
    await _prefs?.setString(_key(_cartKey), jsonEncode(data));
  }

  // ---- Wishlist: list of product ids ----

  List<int> loadWishlist() {
    final String? raw = _prefs?.getString(_key(_wishlistKey));
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List<dynamic>).map((id) => id as int).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveWishlist(List<int> ids) async {
    await _prefs?.setString(_key(_wishlistKey), jsonEncode(ids));
  }

  // ---- Orders ----

  List<Order> loadOrders() {
    final String? raw = _prefs?.getString(_key(_ordersKey));
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List<dynamic>)
          .map((order) => Order.fromJson(order as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveOrders(List<Order> orders) async {
    final String encoded =
        jsonEncode(orders.map((order) => order.toJson()).toList());
    await _prefs?.setString(_key(_ordersKey), encoded);
  }

  // ---- Accounts and the logged-in session ----

  List<AppUser> loadUsers() {
    final String? raw = _prefs?.getString(_usersKey);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List<dynamic>)
          .map((user) => AppUser.fromJson(user as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveUsers(List<AppUser> users) async {
    final String encoded =
        jsonEncode(users.map((user) => user.toJson()).toList());
    await _prefs?.setString(_usersKey, encoded);
  }

  String? loadSessionEmail() => _prefs?.getString(_sessionKey);

  Future<void> saveSessionEmail(String? email) async {
    if (email == null) {
      await _prefs?.remove(_sessionKey);
    } else {
      await _prefs?.setString(_sessionKey, email);
    }
  }
}
