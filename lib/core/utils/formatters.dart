import 'package:intl/intl.dart';

/// Shared currency and date formatting helpers.
class Formatters {
  Formatters._();

  static final DateFormat _dateTimeFormat =
      DateFormat('d MMM yyyy, h:mm a', 'en_US');
  static final DateFormat _dateFormat = DateFormat('d MMM yyyy', 'en_US');

  /// Formats prices as "EGP 38.00" (currency first, always two decimal places).
  static String price(num amount) {
    return 'EGP ${amount.toStringAsFixed(2)}';
  }

  /// Parses a UTC ISO-8601 string (ending in Z) and formats it in local time.
  static String dateTime(String utcIso) {
    final local = DateTime.parse(utcIso).toLocal();
    return _dateTimeFormat.format(local);
  }

  /// Formats a [DateTime] (assumed UTC if marked UTC) in local time.
  static String localDateTime(DateTime dateTime) {
    return _dateTimeFormat.format(dateTime.toLocal());
  }

  /// Parses a UTC ISO-8601 string and formats just the local calendar date.
  static String dateOnly(String utcIso) {
    final local = DateTime.parse(utcIso).toLocal();
    return _dateFormat.format(local);
  }
}
