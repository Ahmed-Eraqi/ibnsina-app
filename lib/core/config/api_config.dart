/// Central API connection configuration.
///
/// Local dev uses USB port forwarding (`adb reverse tcp:5055 tcp:5055`),
/// so the Android phone reaches the PC's API via http://localhost:5055.
/// If testing unplugged over Wi-Fi, temporarily change [baseUrl] to
/// `http://<YOUR-PC-LAN-IP>:5055`.
class ApiConfig {
  ApiConfig._();

  static const String baseUrl = 'http://localhost:5055';

  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 15);
  static const Duration sendTimeout = Duration(seconds: 15);

  /// Turns a relative image path from the API (e.g. "/images/products/p1.jpg")
  /// into a full URL, while leaving already-complete http(s) URLs untouched.
  static String? resolveImageUrl(String? imageUrl) {
    if (imageUrl == null) return null;
    final trimmed = imageUrl.trim();
    if (trimmed.isEmpty) return null;

    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }

    final path = trimmed.startsWith('/') ? trimmed : '/$trimmed';
    return '$baseUrl$path';
  }
}
