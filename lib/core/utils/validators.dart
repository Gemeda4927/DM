/// Shared form validators. Each returns an error message, or `null` if valid.
abstract final class Validators {
  static final _phone = RegExp(r'^(\+251|0)[79]\d{8}$');
  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]{2,}$');

  static const int minPasswordLength = 8;

  static String? phone(String? value) =>
      _phone.hasMatch((value ?? '').replaceAll(' ', ''))
      ? null
      : 'Enter a valid Ethiopian number (09… or 07…)';

  static String? email(String? value) => _email.hasMatch((value ?? '').trim())
      ? null
      : 'Enter a valid email address';

  static String? name(String? value) =>
      (value ?? '').trim().length < 3 ? 'Please enter your full name' : null;

  static String? password(String? value) =>
      (value ?? '').isEmpty ? 'Enter your password' : null;

  static String? newPassword(String? value) =>
      (value ?? '').length < minPasswordLength
      ? 'Use at least $minPasswordLength characters'
      : null;

  /// Converts `+251 9…` and `09…` to one format: `09XXXXXXXX`.
  static String normalizePhone(String value) =>
      value.replaceAll(' ', '').replaceFirst('+251', '0');
}
