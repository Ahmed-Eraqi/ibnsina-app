/// Central API connection configuration.
///
/// Local dev uses USB port forwarding (`adb reverse tcp:5055 tcp:5055`),
/// so [baseUrl] defaults to `http://localhost:5055`.
/// Override at build/run time for LAN or hosted deployments with:
/// `flutter run --dart-define=API_BASE_URL=https://api.example.com`
class ApiConfig {
  ApiConfig._();

  static const String _rawBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:5055',
  );

  /// Active API base URL with any trailing slash removed cleanly.
  static String get baseUrl => normalizeBaseUrl(_rawBaseUrl);

  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 15);
  static const Duration sendTimeout = Duration(seconds: 15);

  /// Strips whitespace and any trailing slashes from a configured base URL.
  static String normalizeBaseUrl(String raw) {
    var trimmed = raw.trim();
    while (trimmed.endsWith('/')) {
      trimmed = trimmed.substring(0, trimmed.length - 1);
    }
    return trimmed;
  }

  /// Turns a relative image path from the API (e.g. "/images/products/p1.jpg")
  /// into a full URL, while leaving already-complete http(s) URLs untouched.
  static String? resolveImageUrl(
    String? imageUrl, {
    String? overrideBaseUrl,
  }) {
    if (imageUrl == null) return null;
    final trimmed = imageUrl.trim();
    if (trimmed.isEmpty) return null;

    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }

    final resolvedBase =
        overrideBaseUrl != null ? normalizeBaseUrl(overrideBaseUrl) : baseUrl;
    final path = trimmed.startsWith('/') ? trimmed : '/$trimmed';
    return '$resolvedBase$path';
  }
}
