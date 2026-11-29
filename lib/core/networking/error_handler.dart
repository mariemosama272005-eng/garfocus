import 'package:dio/dio.dart';

class DioErrorHandler {
  static String handle(DioException e) {
    final responseData = e.response?.data;

    if (responseData != null) {
      if (responseData is Map) {
        // 1. Check Laravel-style validation errors: {"errors": {"field": ["msg"]}}
        final errors = responseData['errors'];
        if (errors is Map && errors.isNotEmpty) {
          final firstError = errors.values.first;
          if (firstError is List && firstError.isNotEmpty) {
            return firstError.first.toString();
          }
          return firstError.toString();
        } else if (errors is List && errors.isNotEmpty) {
          return errors.first.toString();
        } else if (errors is String && errors.isNotEmpty) {
          return errors;
        }

        // 2. Check "message" field (could be String or List from NestJS/Express)
        final message = responseData['message'];
        if (message is String && message.isNotEmpty) {
          return message;
        } else if (message is List && message.isNotEmpty) {
          return message.first.toString();
        }

        // 3. Check "error" field
        final error = responseData['error'];
        if (error is String && error.isNotEmpty) {
          return error;
        } else if (error is Map && error.isNotEmpty) {
          final msg = error['message'] ?? error['detail'];
          if (msg != null && msg.toString().isNotEmpty) {
            return msg.toString();
          }
        }

        // 4. Check "detail" or "msg" field (FastAPI/Django)
        final detail = responseData['detail'] ?? responseData['msg'];
        if (detail is String && detail.isNotEmpty) {
          return detail;
        } else if (detail is List && detail.isNotEmpty) {
          return detail.first.toString();
        }
      } else if (responseData is String && responseData.isNotEmpty) {
        // Avoid showing HTML error pages
        if (!responseData.contains('<html') &&
            !responseData.contains('<!DOCTYPE')) {
          return responseData.trim();
        }
      }
    }

    // Handle Dio exception types
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        return 'Connection timed out. Please check your internet connection.';

      case DioExceptionType.sendTimeout:
        return 'Request timed out. Please try again.';

      case DioExceptionType.receiveTimeout:
        return 'Server took too long to respond. Please try again.';

      case DioExceptionType.connectionError:
        final errorString = e.error?.toString().toLowerCase() ?? '';
        if (errorString.contains('failed host lookup') ||
            errorString.contains('nodename nor servname')) {
          return 'Unable to reach the server. The server tunnel or host may be offline or expired.';
        } else if (errorString.contains('connection refused')) {
          return 'Connection refused. Please ensure your backend server is running.';
        } else if (errorString.contains('permission denied')) {
          return 'Network permission denied. Please verify app internet permissions.';
        }
        return 'No internet connection or server is unreachable. Please try again.';

      case DioExceptionType.badCertificate:
        return 'Secure connection failed.';

      case DioExceptionType.cancel:
        return 'Request was cancelled.';

      case DioExceptionType.badResponse:
        return _handleStatusCode(e.response?.statusCode);

      case DioExceptionType.unknown:
        return 'Network error occurred. Please check your connection and try again.';

      case DioExceptionType.transformTimeout:
        return 'Response processing timed out. Please try again.';
    }
  }

  static String _handleStatusCode(int? statusCode) {
    switch (statusCode) {
      case 400:
        return 'Bad request. Please verify your data and try again.';

      case 401:
        return 'Invalid email or password.';

      case 403:
        return 'Access denied. You do not have permission.';

      case 404:
        return 'The requested resource or account was not found.';

      case 409:
        return 'An account with this email already exists.';

      case 422:
        return 'Validation failed. Please check your entered data.';

      case 429:
        return 'Too many requests. Please wait a moment and try again.';

      case 500:
        return 'Server error. Please try again later.';

      case 502:
        return 'Bad gateway. The server is temporarily unavailable.';

      case 503:
        return 'Service unavailable. Please try again later.';

      case 504:
        return 'Gateway timeout. Server took too long to respond.';

      default:
        return 'Something went wrong. Please try again.';
    }
  }
}
