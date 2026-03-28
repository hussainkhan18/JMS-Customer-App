import 'dart:async';
import 'dart:io';

/// Custom exception class for API and network errors
class AppException implements Exception {
  final String message;
  final String? code;
  final dynamic originalError;

  AppException({
    required this.message,
    this.code,
    this.originalError,
  });

  /// User-friendly message for displaying in UI
  String get userMessage => message;

  @override
  String toString() => 'AppException: $message (code: $code)';
}

/// Handle different types of exceptions and return user-friendly message
String getErrorMessage(dynamic error) {
  if (error is AppException) {
    return error.userMessage;
  }

  if (error is SocketException) {
    if (error.message.contains('Network is unreachable')) {
      return 'No internet connection. Please check your network.';
    } else if (error.message.contains('Connection refused')) {
      return 'Connection refused. Server may be offline.';
    } else if (error.message.contains('Connection reset')) {
      return 'Connection lost. Please try again.';
    }
    return 'Network error occurred. Please check your connection.';
  }

  if (error is TimeoutException) {
    return 'Request timed out. Please check your connection and try again.';
  }

  if (error is FormatException) {
    return 'Something went wrong while processing the data.';
  }

  if (error is HttpException) {
    return 'Server error occurred. Please try again later.';
  }

  // Generic exception
  String errorStr = error.toString();
  if (errorStr.contains('Exception:')) {
    errorStr = errorStr.replaceAll('Exception: ', '');
  }

  // If it's already a user-friendly message, return it
  if (errorStr.contains('Failed to') ||
      errorStr.contains('Error') ||
      errorStr.contains('not found')) {
    return errorStr;
  }

  return 'Something went wrong. Please try again.';
}
