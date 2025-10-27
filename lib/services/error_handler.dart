// lib/services/error_handler.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ErrorHandler {
  // Singleton pattern
  static final ErrorHandler _instance = ErrorHandler._internal();
  factory ErrorHandler() => _instance;
  ErrorHandler._internal();

  // Handle Firebase Auth errors
  static String handleAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'The email address is not valid.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'operation-not-allowed':
        return 'This operation is not allowed. Contact support.';
      case 'too-many-requests':
        return 'Too many login attempts. Please try again later.';
      case 'requires-recent-login':
        return 'Please log in again to complete this action.';
      case 'network-request-failed':
        return 'Network error. Check your internet connection.';
      default:
        return 'Authentication error: ${e.message ?? "Unknown error"}';
    }
  }

  // Handle Firestore errors
  static String handleFirestoreError(FirebaseException e) {
    switch (e.code) {
      case 'permission-denied':
        return 'You don\'t have permission to perform this action.';
      case 'unavailable':
        return 'Service temporarily unavailable. Please try again.';
      case 'not-found':
        return 'The requested data was not found.';
      case 'already-exists':
        return 'This data already exists.';
      case 'resource-exhausted':
        return 'Too many requests. Please try again later.';
      case 'cancelled':
        return 'Operation was cancelled.';
      case 'data-loss':
        return 'Data loss detected. Please contact support.';
      case 'unauthenticated':
        return 'You must be logged in to perform this action.';
      case 'deadline-exceeded':
        return 'Operation timed out. Please try again.';
      case 'network-request-failed':
        return 'Network error. Check your internet connection.';
      default:
        return 'Database error: ${e.message ?? "Unknown error"}';
    }
  }

  // Handle general exceptions
  static String handleGeneralError(dynamic error) {
    if (error is FirebaseAuthException) {
      return handleAuthError(error);
    } else if (error is FirebaseException) {
      return handleFirestoreError(error);
    } else if (error is FormatException) {
      return 'Invalid data format. Please check your input.';
    } else if (error is TypeError) {
      return 'Data type error. Please try again.';
    } else {
      return 'An unexpected error occurred: ${error.toString()}';
    }
  }

  // Show error dialog
  static void showErrorDialog(BuildContext context, String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.error_outline, color: Colors.red),
            SizedBox(width: 8),
            Text(title),
          ],
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  // Show error snackbar
  static void showErrorSnackbar(BuildContext context, String message, {Duration? duration}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.error_outline, color: Colors.white),
            SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red[700],
        duration: duration ?? Duration(seconds: 4),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'Dismiss',
          textColor: Colors.white,
          onPressed: () {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
          },
        ),
      ),
    );
  }

  // Show success snackbar
  static void showSuccessSnackbar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle_outline, color: Colors.white),
            SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.green[700],
        duration: Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // Show warning snackbar
  static void showWarningSnackbar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.warning_amber_outlined, color: Colors.white),
            SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.orange[700],
        duration: Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // Try-catch wrapper with automatic error handling
  static Future<T?> tryAsync<T>(
      BuildContext context,
      Future<T> Function() operation, {
        String? errorMessage,
        bool showDialog = false,
        VoidCallback? onError,
      }) async {
    try {
      return await operation();
    } on FirebaseAuthException catch (e) {
      final message = errorMessage ?? handleAuthError(e);
      if (showDialog) {
        showErrorDialog(context, 'Authentication Error', message);
      } else {
        showErrorSnackbar(context, message);
      }
      onError?.call();
      return null;
    } on FirebaseException catch (e) {
      final message = errorMessage ?? handleFirestoreError(e);
      if (showDialog) {
        showErrorDialog(context, 'Database Error', message);
      } else {
        showErrorSnackbar(context, message);
      }
      onError?.call();
      return null;
    } catch (e) {
      final message = errorMessage ?? handleGeneralError(e);
      if (showDialog) {
        showErrorDialog(context, 'Error', message);
      } else {
        showErrorSnackbar(context, message);
      }
      onError?.call();
      return null;
    }
  }

  // Log error for debugging
  static void logError(String location, dynamic error, [StackTrace? stackTrace]) {
    print('ERROR at $location: $error');
    if (stackTrace != null) {
      print('StackTrace: $stackTrace');
    }
  }

  // Validate input
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    final emailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
    if (!emailRegex.hasMatch(value)) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  static String? validateNumber(String? value, String fieldName, {double? min, double? max}) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required';
    }
    final number = double.tryParse(value);
    if (number == null) {
      return 'Please enter a valid number';
    }
    if (min != null && number < min) {
      return '$fieldName must be at least $min';
    }
    if (max != null && number > max) {
      return '$fieldName must be at most $max';
    }
    return null;
  }
}

// Extension for easy error handling in widgets
extension ErrorHandlerExtension on BuildContext {
  void showError(String message) {
    ErrorHandler.showErrorSnackbar(this, message);
  }

  void showSuccess(String message) {
    ErrorHandler.showSuccessSnackbar(this, message);
  }

  void showWarning(String message) {
    ErrorHandler.showWarningSnackbar(this, message);
  }
}