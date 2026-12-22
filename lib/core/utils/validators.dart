/// Client-side form validators mirroring backend ValidationService,
/// OrderService, and FakePaymentService rules.
class Validators {
  Validators._();

  // Same complexity rule as backend ValidationService.PasswordRegex
  static final RegExp _passwordRegex = RegExp(
    r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[^a-zA-Z0-9]).{8,100}$',
  );

  // Egyptian phone format cap: 8 to 11 digits (subset of backend ValidationService 8-15 digits)
  static final RegExp _phoneRegex = RegExp(r'^[0-9]{8,11}$');

  static final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final RegExp _digitsOnlyRegex = RegExp(r'^[0-9]+$');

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
    if (value == null ||
        value.trim().isEmpty ||
        !_passwordRegex.hasMatch(value)) {
      return 'Use 8-100 characters with uppercase, lowercase, a number, and a symbol.';
    }
    return null;
  }

  /// Optional phone: empty is valid; otherwise 8 to 11 digits (e.g. 01012345678).
  static String? optionalPhone(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return null;
    }

    // Mirror backend CleanPhone: keep only digits before checking length.
    final cleaned = trimmed.replaceAll(RegExp(r'[^0-9]'), '');
    if (!_phoneRegex.hasMatch(cleaned)) {
      return 'Enter a valid phone number (8 to 11 digits).';
    }
    return null;
  }

  /// Required delivery address on checkout (matches OrderService 5-300 char rule).
  static String? shippingAddress(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Enter a delivery address.';
    }
    if (trimmed.length < 5 || trimmed.length > 300) {
      return 'Delivery address must be between 5 and 300 characters.';
    }
    return null;
  }

  /// Optional saved address in Profile (empty clears it; otherwise max 300 chars).
  static String? optionalAddress(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return null;
    }
    if (trimmed.length < 5 || trimmed.length > 300) {
      return 'Address must be between 5 and 300 characters.';
    }
    return null;
  }

  // Local card format checks matching Infrastructure/Payments/FakePaymentService.cs.
  static String? cardHolderName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Enter the name on the card.';
    }
    if (trimmed.length > 100) {
      return 'Cardholder name is too long.';
    }
    return null;
  }

  static String? cardNumber(String? value) {
    final digits = (value ?? '').replaceAll(RegExp(r'[\s-]'), '');
    if (digits.length < 13 ||
        digits.length > 19 ||
        !_digitsOnlyRegex.hasMatch(digits)) {
      return 'Enter a valid card number (13 to 19 digits).';
    }
    return null;
  }

  static String? cardExpiry(String? value, {DateTime? nowUtc}) {
    final cleaned = (value ?? '').replaceAll(' ', '');
    final parts = cleaned.split('/');
    if (parts.length != 2) {
      return 'Use MM/YY format.';
    }

    final month = int.tryParse(parts[0]);
    if (month == null || month < 1 || month > 12) {
      return 'Enter a valid month (01 to 12).';
    }

    final yearText = parts[1];
    if (yearText.length != 2 && yearText.length != 4) {
      return 'Use MM/YY format.';
    }

    var year = int.tryParse(yearText);
    if (year == null) {
      return 'Use MM/YY format.';
    }
    if (yearText.length == 2) {
      year += 2000;
    }

    final now = nowUtc ?? DateTime.now().toUtc();
    final isNotExpired =
        year > now.year || (year == now.year && month >= now.month);
    if (!isNotExpired) {
      return 'This card has expired.';
    }
    return null;
  }

  static String? cardCvv(String? value) {
    final trimmed = value?.trim() ?? '';
    if ((trimmed.length != 3 && trimmed.length != 4) ||
        !_digitsOnlyRegex.hasMatch(trimmed)) {
      return 'Enter a valid 3 or 4 digit CVV.';
    }
    return null;
  }
}
