class Validators {
  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static const int minPasswordLength = 8;

  static bool isValidEmail(String value) {
    return _emailPattern.hasMatch(value.trim());
  }

  static String? passwordError(String password) {
    if (password.length < minPasswordLength) {
      return 'A senha precisa ter pelo menos $minPasswordLength caracteres.';
    }
    return null;
  }

  static bool isFullName(String value) {
    final parts = value
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty);
    return parts.length >= 2;
  }
}