import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import '../models/auth_response.dart';
import '../models/user.dart';

/// Calls all /api/Auth endpoints and parses hand-written models.
class AuthService {
  AuthService(this._apiClient);

  final ApiClient _apiClient;

  Future<AuthResponse> login({
    required String email,
    required String password,
  }) {
    return _apiClient.run(() async {
      final response = await _apiClient.dio.post<Map<String, dynamic>>(
        '/api/Auth/login',
        data: {
          'email': email.trim(),
          'password': password,
        },
      );
      return AuthResponse.fromJson(_requireMap(response.data));
    });
  }

  Future<AuthResponse> register({
    required String fullName,
    required String email,
    required String password,
    String? phone,
  }) {
    final trimmedPhone = phone?.trim();

    return _apiClient.run(() async {
      final response = await _apiClient.dio.post<Map<String, dynamic>>(
        '/api/Auth/register',
        data: {
          'fullName': fullName.trim(),
          'email': email.trim(),
          'password': password,
          'phone': (trimmedPhone == null || trimmedPhone.isEmpty)
              ? null
              : trimmedPhone,
        },
      );
      return AuthResponse.fromJson(_requireMap(response.data));
    });
  }

  /// Uses ApiClient's single-flight refresh lock so manual refreshes never
  /// race with an automatic 401 refresh.
  Future<AuthResponse> refreshSession() async {
    final data = await _apiClient.refreshTokens();
    return AuthResponse.fromJson(data);
  }

  Future<User> getMe() {
    return _apiClient.run(() async {
      final response = await _apiClient.dio.get<Map<String, dynamic>>(
        '/api/Auth/me',
      );
      return User.fromJson(_requireMap(response.data));
    });
  }

  Future<User> updateProfile({
    required String fullName,
    String? phone,
    String? address,
  }) {
    final trimmedPhone = phone?.trim();
    final trimmedAddress = address?.trim();

    return _apiClient.run(() async {
      final response = await _apiClient.dio.put<Map<String, dynamic>>(
        '/api/Auth/me',
        data: {
          'fullName': fullName.trim(),
          'phone': (trimmedPhone == null || trimmedPhone.isEmpty)
              ? null
              : trimmedPhone,
          'address': (trimmedAddress == null || trimmedAddress.isEmpty)
              ? null
              : trimmedAddress,
        },
      );
      return User.fromJson(_requireMap(response.data));
    });
  }

  Future<void> logout() {
    return _apiClient.run(() async {
      await _apiClient.dio.post<void>('/api/Auth/logout');
    });
  }

  Map<String, dynamic> _requireMap(Map<String, dynamic>? data) {
    if (data == null) {
      throw const ApiException(
        message: 'Unexpected empty response from the server.',
      );
    }
    return data;
  }
}
