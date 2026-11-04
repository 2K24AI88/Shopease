/// Small form-validation helpers shared by the login and sign-up screens.

final RegExp _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

String? validateEmail(String? value) {
  final String text = (value ?? '').trim();
  if (text.isEmpty) return 'Please enter your email';
  if (!_emailPattern.hasMatch(text)) return 'Enter a valid email address';
  return null;
}

String? validatePassword(String? value) {
  final String text = value ?? '';
  if (text.isEmpty) return 'Please enter your password';
  if (text.length < 6) return 'Password must be at least 6 characters';
  return null;
}
