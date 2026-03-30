import 'package:dio/dio.dart';

/// Generic wrapper for API results — avoids throwing from repositories.
sealed class ApiResult<T> {
  const ApiResult();
}

final class ApiSuccess<T> extends ApiResult<T> {
  final T data;
  const ApiSuccess(this.data);
}

final class ApiError<T> extends ApiResult<T> {
  final String message;
  final int? statusCode;
  const ApiError(this.message, {this.statusCode});
}

/// Maps a DioException to a user-friendly message.
String mapDioError(DioException e) {
  switch (e.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.sendTimeout:
      return 'Connection timed out. Check your internet.';
    case DioExceptionType.connectionError:
      return 'No internet connection.';
    case DioExceptionType.badResponse:
      final code = e.response?.statusCode;
      final detail = e.response?.data?['detail'];
      if (detail is String) return detail;
      if (code == 401) return 'Session expired. Please log in again.';
      if (code == 403) return 'Access denied.';
      if (code == 404) return 'Resource not found.';
      if (code != null && code >= 500) return 'Server error. Try again later.';
      return 'Something went wrong.';
    default:
      return 'An unexpected error occurred.';
  }
}
