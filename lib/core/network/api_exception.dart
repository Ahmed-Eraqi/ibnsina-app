import 'package:dio/dio.dart';

/// Turns any network or backend error into one readable message for the UI.
class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.fieldErrors,
  });

  final String message;
  final int? statusCode;
  final Map<String, List<String>>? fieldErrors;

  factory ApiException.fromDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const ApiException(
          message: 'The request timed out. Please try again.',
        );

      case DioExceptionType.connectionError:
        return const ApiException(
          message:
              'Cannot reach the server. Check your connection and try again.',
        );

      case DioExceptionType.cancel:
        return const ApiException(message: 'The request was cancelled.');

      case DioExceptionType.badResponse:
        return _fromResponse(error.response);

      case DioExceptionType.badCertificate:
        return const ApiException(
          message: 'Secure connection failed. Please try again later.',
        );

      case DioExceptionType.unknown:
        return const ApiException(
          message:
              'Cannot reach the server. Check your connection and try again.',
        );
    }
  }

  static ApiException _fromResponse(Response<dynamic>? response) {
    final statusCode = response?.statusCode;
    final data = response?.data;

    if (data is Map<String, dynamic>) {
      // Standard backend error shape: { "message": "..." }
      final directMessage = data['message'];
      if (directMessage is String && directMessage.trim().isNotEmpty) {
        return ApiException(
          message: directMessage.trim(),
          statusCode: statusCode,
        );
      }

      // ASP.NET Core model validation shape: { "errors": { "Field": ["..."] } }
      final rawErrors = data['errors'];
      if (rawErrors is Map) {
        final parsed = <String, List<String>>{};
        final messages = <String>[];

        for (final entry in rawErrors.entries) {
          final key = entry.key.toString();
          final value = entry.value;
          if (value is List) {
            final fieldList = value
                .map((item) => item.toString().trim())
                .where((text) => text.isNotEmpty)
                .toList();
            if (fieldList.isNotEmpty) {
              parsed[key] = fieldList;
              messages.addAll(fieldList);
            }
          }
        }

        if (messages.isNotEmpty) {
          return ApiException(
            message: messages.first,
            statusCode: statusCode,
            fieldErrors: parsed,
          );
        }
      }

      // Fallback to ProblemDetails "title" if present
      final title = data['title'];
      if (title is String && title.trim().isNotEmpty) {
        return ApiException(
          message: title.trim(),
          statusCode: statusCode,
        );
      }
    }

    return ApiException(
      message: _defaultMessageForStatus(statusCode),
      statusCode: statusCode,
    );
  }

  static String _defaultMessageForStatus(int? statusCode) {
    switch (statusCode) {
      case 400:
        return 'Please check your input and try again.';
      case 401:
        return 'Your session has expired. Please sign in again.';
      case 403:
        return 'You do not have permission to perform this action.';
      case 404:
        return 'The requested item could not be found.';
      case 409:
        return 'This action could not be completed due to a conflict.';
      case 413:
        return 'Image is too large. Please choose a file under 5 MB.';
      default:
        if (statusCode != null && statusCode >= 500) {
          return 'Something went wrong on the server. Please try again.';
        }
        return 'Something went wrong. Please try again.';
    }
  }

  @override
  String toString() => message;
}
