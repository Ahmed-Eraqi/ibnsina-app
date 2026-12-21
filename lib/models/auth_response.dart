import 'user.dart';

/// Matches backend Application.DTOs.AuthResponseDto:
/// { token, expiresAt, refreshToken, user }.
class AuthResponse {
  const AuthResponse({
    required this.token,
    required this.expiresAt,
    required this.refreshToken,
    required this.user,
  });

  final String token;
  final DateTime expiresAt;
  final String refreshToken;
  final User user;

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    final expiresAtRaw = json['expiresAt'] as String?;

    return AuthResponse(
      token: (json['token'] as String?) ?? '',
      expiresAt: expiresAtRaw != null
          ? DateTime.parse(expiresAtRaw)
          : DateTime.now().toUtc(),
      refreshToken: (json['refreshToken'] as String?) ?? '',
      user: User.fromJson(json['user'] as Map<String, dynamic>),
    );
  }
}
