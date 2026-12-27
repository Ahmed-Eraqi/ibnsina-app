import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../config/api_config.dart';
import 'api_exception.dart';
import 'token_storage.dart';

/// Shared HTTP client with Bearer auth and single-flight rotating token refresh.
class ApiClient {
  ApiClient({
    required this.tokenStorage,
    this.onSessionExpired,
  })  : dio = Dio(_baseOptions),
        // Separate plain Dio with no interceptors so refresh calls can never loop or deadlock.
        _refreshDio = Dio(_baseOptions) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: _handleRequest,
        onError: _handleError,
      ),
    );
  }

  static BaseOptions get _baseOptions => BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: ApiConfig.connectTimeout,
        receiveTimeout: ApiConfig.receiveTimeout,
        sendTimeout: ApiConfig.sendTimeout,
        headers: const {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      );

  static const String _retriedKey = '_auth_retried';

  /// Optional `extra` factory (`Future<FormData> Function()`) so multipart
  /// uploads can rebuild a fresh unfinalized FormData on 401 refresh retries.
  static const String formDataBuilderKey = '_form_data_builder';

  final Dio dio;
  final Dio _refreshDio;
  final TokenStorage tokenStorage;

  /// Called when a refresh attempt is rejected so the app can return to guest mode.
  VoidCallback? onSessionExpired;

  // Holds the in-flight refresh so automatic 401s and manual refreshes share one rotating call.
  Completer<Map<String, dynamic>?>? _refreshCompleter;

  bool _isPublicAuthPath(String path) {
    final normalized = path.toLowerCase();
    return normalized.endsWith('/api/auth/login') ||
        normalized.endsWith('/api/auth/register') ||
        normalized.endsWith('/api/auth/refresh');
  }

  Future<void> _handleRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.data is FormData) {
      // Remove default JSON Content-Type so Dio sets multipart/form-data + boundary.
      options.headers.remove('Content-Type');
      options.headers.remove('content-type');
      options.contentType = Headers.multipartFormDataContentType;
    }
    if (!_isPublicAuthPath(options.path)) {
      final token = await tokenStorage.getAccessToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  Future<void> _handleError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final statusCode = err.response?.statusCode;
    final options = err.requestOptions;
    final alreadyRetried = options.extra[_retriedKey] == true;

    // Only attempt a token refresh on 401 for non-auth endpoints that haven't retried yet.
    if (statusCode != 401 ||
        alreadyRetried ||
        _isPublicAuthPath(options.path)) {
      handler.next(err);
      return;
    }

    final storedRefreshToken = await tokenStorage.getRefreshToken();
    if (storedRefreshToken == null || storedRefreshToken.isEmpty) {
      handler.next(err);
      return;
    }

    final refreshedData = await _refreshTokensInternal(rethrowOnError: false);
    final newAccessToken = refreshedData?['token'] as String?;
    if (newAccessToken == null || newAccessToken.isEmpty) {
      handler.next(err);
      return;
    }

    // Retry the original request once with the refreshed access token.
    options.headers['Authorization'] = 'Bearer $newAccessToken';
    options.extra[_retriedKey] = true;

    // Dio FormData cannot be reused once finalized; rebuild or clone before retrying.
    final formDataBuilder = options.extra[formDataBuilderKey];
    if (formDataBuilder is Future<FormData> Function()) {
      options.data = await formDataBuilder();
      options.headers.remove('Content-Type');
      options.headers.remove('content-type');
      options.contentType = Headers.multipartFormDataContentType;
    } else if (options.data is FormData) {
      options.data = (options.data as FormData).clone();
      options.headers.remove('Content-Type');
      options.headers.remove('content-type');
      options.contentType = Headers.multipartFormDataContentType;
    }

    try {
      final retryResponse = await dio.fetch<dynamic>(options);
      handler.resolve(retryResponse);
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  /// Refreshes the rotating token pair through the single-flight lock and returns
  /// the raw AuthResponseDto JSON map so callers can also update the cached user.
  Future<Map<String, dynamic>> refreshTokens() async {
    final data = await _refreshTokensInternal(rethrowOnError: true);
    if (data == null) {
      throw const ApiException(
        message: 'Your session has expired. Please sign in again.',
        statusCode: 401,
      );
    }
    return data;
  }

  Future<Map<String, dynamic>?> _refreshTokensInternal({
    required bool rethrowOnError,
  }) async {
    // If another request is already refreshing, wait for that exact rotating call.
    if (_refreshCompleter != null) {
      return _refreshCompleter!.future;
    }

    final completer = Completer<Map<String, dynamic>?>();
    _refreshCompleter = completer;

    try {
      final refreshToken = await tokenStorage.getRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) {
        completer.complete(null);
        return null;
      }

      final response = await _refreshDio.post<Map<String, dynamic>>(
        '/api/Auth/refresh',
        data: {'refreshToken': refreshToken},
      );

      final data = response.data;
      final newToken = data?['token'] as String?;
      final newRefreshToken = data?['refreshToken'] as String?;

      if (data == null ||
          newToken == null ||
          newToken.isEmpty ||
          newRefreshToken == null ||
          newRefreshToken.isEmpty) {
        await _clearSession();
        completer.complete(null);
        return null;
      }

      await tokenStorage.saveTokens(
        accessToken: newToken,
        refreshToken: newRefreshToken,
      );

      completer.complete(data);
      return data;
    } on DioException catch (error) {
      final statusCode = error.response?.statusCode;
      // Only wipe tokens when the server explicitly rejects the refresh token.
      if (statusCode == 401 || statusCode == 400) {
        await _clearSession();
      }
      completer.complete(null);
      if (rethrowOnError) {
        throw ApiException.fromDioException(error);
      }
      return null;
    } catch (_) {
      completer.complete(null);
      if (rethrowOnError) {
        throw const ApiException(
          message: 'Could not refresh your session. Please try again.',
        );
      }
      return null;
    } finally {
      _refreshCompleter = null;
    }
  }

  Future<void> _clearSession() async {
    await tokenStorage.clearTokens();
    onSessionExpired?.call();
  }

  /// Helper that runs a Dio call and rethrows any [DioException] as [ApiException].
  Future<T> run<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }
}
