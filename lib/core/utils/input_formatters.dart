import 'package:flutter/services.dart';

/// Groups card digits into 4-digit chunks, capped strictly at 16 digits
/// (`XXXX XXXX XXXX XXXX`). Card digits are never stored or logged.
class CardNumberInputFormatter extends TextInputFormatter {
  static const int maxDigits = 16;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    final clipped =
        digits.length > maxDigits ? digits.substring(0, maxDigits) : digits;

    final buffer = StringBuffer();
    for (int i = 0; i < clipped.length; i++) {
      if (i > 0 && i % 4 == 0) {
        buffer.write(' ');
      }
      buffer.write(clipped[i]);
    }

    final formatted = buffer.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

/// Formats up to 4 numeric digits as `MM/YY` (5 chars max).
class CardExpiryInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    final clipped = digits.length > 4 ? digits.substring(0, 4) : digits;

    final formatted = clipped.length <= 2
        ? clipped
        : '${clipped.substring(0, 2)}/${clipped.substring(2)}';

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

/// Filters phone input to digits, spaces, and dashes, capped strictly at 11 digits
/// (e.g. `01012345678`) so users cannot type infinitely.
class PhoneInputFormatter extends TextInputFormatter {
  static const int maxDigits = 11;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final raw = newValue.text;
    final buffer = StringBuffer();
    var digitCount = 0;

    for (int i = 0; i < raw.length; i++) {
      final ch = raw[i];
      if (ch.codeUnitAt(0) >= 48 && ch.codeUnitAt(0) <= 57) {
        if (digitCount < maxDigits) {
          buffer.write(ch);
          digitCount++;
        }
      } else if ((ch == ' ' || ch == '-') &&
          buffer.isNotEmpty &&
          digitCount < maxDigits) {
        buffer.write(ch);
      }
    }

    final formatted = buffer.toString();
    final selectionOffset =
        newValue.selection.baseOffset.clamp(0, formatted.length);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: selectionOffset),
    );
  }
}
