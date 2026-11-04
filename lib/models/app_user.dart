/// A registered ShopEase customer.
///
/// DEMO NOTE: the password is stored on the device only, to keep the project
/// simple (no server). A real app would send it to a backend that stores a
/// hashed password.
class AppUser {
  const AppUser({
    required this.name,
    required this.email,
    required this.phone,
    required this.password,
  });

  final String name;
  final String email;
  final String phone;
  final String password;

  /// First name, used in the "Hello, ..." greeting.
  String get firstName {
    final String trimmed = name.trim();
    if (trimmed.isEmpty) return 'there';
    return trimmed.split(' ').first;
  }

  /// Two letters for the avatar, for example "AK".
  String get initials {
    final List<String> parts =
        name.trim().split(' ').where((part) => part.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    return parts.take(2).map((part) => part[0].toUpperCase()).join();
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'phone': phone,
        'password': password,
      };

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        name: json['name'] as String,
        email: json['email'] as String,
        phone: (json['phone'] as String?) ?? '',
        password: json['password'] as String,
      );
}
