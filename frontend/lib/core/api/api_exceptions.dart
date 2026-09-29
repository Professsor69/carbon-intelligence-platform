import 'package:dio/dio.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic details;

  ApiException({
    required this.message,
    this.statusCode,
    this.details,
  });

  factory ApiException.fromDioError(DioException error) {
    if (error.response != null) {
      final statusCode = error.response?.statusCode;
      final data = error.response?.data;

      String message = 'An unexpected server error occurred ($statusCode)';
      if (data is Map && data.containsKey('detail')) {
        final detail = data['detail'];
        if (detail is String) {
          message = detail;
        } else if (detail is List && detail.isNotEmpty) {
          // Pydantic validation error array
          final first = detail.first;
          if (first is Map && first.containsKey('msg')) {
            message = first['msg'];
          }
        }
      }

      return ApiException(
        message: message,
        statusCode: statusCode,
        details: data,
      );
    }

    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      return ApiException(
        message: 'Connection timed out. Please check your internet or server status.',
      );
    }

    if (error.type == DioExceptionType.connectionError) {
      return ApiException(
        message: 'Unable to connect to the Carbon Intelligence backend. Ensure the server is running.',
      );
    }

    return ApiException(message: error.message ?? 'Network error occurred');
  }

  @override
  String toString() => message;
}
