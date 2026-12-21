/// Client-side form validators mirroring backend Application.Services.ValidationService.
class Validators {
  Validators._();

  // Same complexity rule as backend ValidationService.PasswordRegex
  static final RegExp _passwordRegex = RegExp(
    r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[^a-zA-Z0-9]).{8,100}$',
  );

  // Same rule as backend ValidationService.PhoneRegex (after stripping spaces/dashes)
  static final RegExp _phoneRegex = RegExp(r'^\+?[0-9]{8,15}$');

  static final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? fullName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Enter your full name.';
    }
    if (trimmed.length > 100) {
      return 'Full name must be 100 characters or fewer.';
    }
    return null;
  }

  static String? email(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Enter your email address.';
    }
    if (trimmed.length > 150 || !_emailRegex.hasMatch(trimmed)) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  static String? loginPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Enter your password.';
    }
    return null;
  }

  static String? registerPassword(String? value) {
    if (value == null || value.trim().isEmpty || !_passwordRegex.hasMatch(value)) {
      return 'Use 8-100 characters with uppercase, lowercase, a number, and a symbol.';
    }
    return null;
  }

  /// Optional phone: empty is valid; otherwise 8-15 digits with optional leading +.
  static String? optionalPhone(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return null;
    }
    if (trimmed.length > 30) {
      return 'Phone number is too long.';
    }

    // Mirror backend CleanPhone: keep only digits and '+' before checking format.
    final cleaned = trimmed.replaceAll(RegExp(r'[^0-9+]'), '');
    if (!_phoneRegex.hasMatch(cleaned)) {
      return 'Enter a valid phone number (8 to 15 digits).';
    }
    return null;
  }
}
