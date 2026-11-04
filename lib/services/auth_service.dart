import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import 'cart_service.dart';
import 'order_service.dart';
import 'storage_service.dart';
import 'wishlist_service.dart';

/// Handles sign up, login and logout. All accounts are saved on the device
/// with SharedPreferences (there is no server in this demo project).
class AuthService extends ChangeNotifier {
  AuthService._();

  /// The one and only instance (singleton).
  static final AuthService instance = AuthService._();

  final List<AppUser> _users = [];
  AppUser? _currentUser;

  AppUser? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;

  /// Emails are compared without capital letters or spaces.
  static String normalizeEmail(String email) => email.trim().toLowerCase();

  /// Restores the saved accounts and the logged-in user (if any).
  void load() {
    _users
      ..clear()
      ..addAll(StorageService.instance.loadUsers());

    final String? sessionEmail = StorageService.instance.loadSessionEmail();
    _currentUser = null;
    if (sessionEmail != null) {
      for (final AppUser user in _users) {
        if (user.email == sessionEmail) {
          _currentUser = user;
        }
      }
    }
    _loadUserData();
    notifyListeners();
  }

  /// Creates an account and logs it in. Returns an error text, or null when
  /// everything went well.
  String? register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) {
    final String cleanEmail = normalizeEmail(email);
    final bool exists = _users.any((user) => user.email == cleanEmail);
    if (exists) {
      return 'An account with this email already exists. Please log in.';
    }

    final AppUser user = AppUser(
      name: name.trim(),
      email: cleanEmail,
      phone: phone.trim(),
      password: password,
    );
    _users.add(user);
    StorageService.instance.saveUsers(List<AppUser>.from(_users));
    _startSession(user);
    return null;
  }

  /// Checks the email and password. Returns an error text, or null when the
  /// login worked.
  String? login({required String email, required String password}) {
    final String cleanEmail = normalizeEmail(email);

    AppUser? found;
    for (final AppUser user in _users) {
      if (user.email == cleanEmail) {
        found = user;
      }
    }

    if (found == null) {
      return 'No account found for this email. Please sign up first.';
    }
    if (found.password != password) {
      return 'Wrong password. Please try again.';
    }
    _startSession(found);
    return null;
  }

  /// Logs out. The account (and its saved orders) stay on the device, so the
  /// customer sees them again after logging back in.
  void logout() {
    _currentUser = null;
    StorageService.instance.saveSessionEmail(null);
    _loadUserData();
    notifyListeners();
  }

  void _startSession(AppUser user) {
    _currentUser = user;
    StorageService.instance.saveSessionEmail(user.email);
    _loadUserData();
    notifyListeners();
  }

  /// Every account has its own cart, wishlist and orders.
  void _loadUserData() {
    StorageService.instance.userEmail = _currentUser?.email;
    CartService.instance.load();
    WishlistService.instance.load();
    OrderService.instance.load();
  }
}
