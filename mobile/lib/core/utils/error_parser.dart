import 'package:flutter/material.dart';

class ErrorParser {
  static String getReadableErrorMessage(dynamic data) {
    if (data == null) return 'Unknown error occurred';

    if (data is Map<String, dynamic>) {
      // Handle the specific error format: {"error":true,"message":"Validation error","code":"invalid","details":{"non_field_errors":["Invalid email or password."]}}
      if (data.containsKey('details') &&
          data['details'] is Map<String, dynamic>) {
        final details = data['details'] as Map<String, dynamic>;

        // Handle non_field_errors in details
        if (details.containsKey('non_field_errors')) {
          final errors = details['non_field_errors'];
          if (errors is List && errors.isNotEmpty) {
            return errors.first.toString();
          }
        }

        // Handle other field errors in details
        final errorMessages = <String>[];
        for (final entry in details.entries) {
          if (entry.value is List && (entry.value as List).isNotEmpty) {
            final errors = entry.value as List;
            // Join multiple errors for the same field
            final fieldErrors = errors.map((e) => e.toString()).join(', ');
            errorMessages.add(_formatFieldError(entry.key, fieldErrors));
          }
        }

        if (errorMessages.isNotEmpty) {
          return errorMessages.join(
            '\n',
          ); // Use newlines to separate different field errors
        }
      }

      // Handle Django REST Framework error format
      if (data.containsKey('detail')) {
        return data['detail'].toString();
      }

      if (data.containsKey('error') && data['error'] is String) {
        return data['error'].toString();
      }

      if (data.containsKey('message')) {
        return data['message'].toString();
      }

      // Handle field-specific errors at root level
      if (data.containsKey('non_field_errors')) {
        final errors = data['non_field_errors'];
        if (errors is List && errors.isNotEmpty) {
          return errors.first.toString();
        }
      }

      // Handle validation errors at root level
      final errorMessages = <String>[];
      data.forEach((key, value) {
        if (key == 'error' ||
            key == 'message' ||
            key == 'details' ||
            key == 'code') {
          return; // Skip these keys as they're handled above
        }

        if (value is List && value.isNotEmpty) {
          // Join multiple errors for the same field
          final fieldErrors = value.map((e) => e.toString()).join(', ');
          errorMessages.add(_formatFieldError(key, fieldErrors));
        } else if (value is String) {
          errorMessages.add(_formatFieldError(key, value));
        }
      });

      if (errorMessages.isNotEmpty) {
        return errorMessages.join(
          '\n',
        ); // Show all errors separated by newlines
      }
    }

    if (data is String) {
      return data;
    }

    return 'Unknown error occurred';
  }

  static String _formatFieldError(String field, String error) {
    // Convert field names to user-friendly format
    switch (field.toLowerCase()) {
      case 'email':
        return 'Email: $error';
      case 'password':
        return 'Password: $error';
      case 'password2':
        return 'Password confirmation: $error';
      case 'username':
        return 'Username: $error';
      case 'first_name':
        return 'First name: $error';
      case 'last_name':
        return 'Last name: $error';
      case 'non_field_errors':
        return error;
      default:
        return '$field: $error';
    }
  }
}

class CustomSnackBar {
  static void showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFFE53E3E),
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.only(
          top: MediaQuery.of(context).padding.top + 20,
          right: 20,
          left: 20,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        duration: const Duration(seconds: 4),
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

  static void showSuccess(BuildContext context, String message) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(
              Icons.check_circle_outline,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF38A169),
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.only(
          top: MediaQuery.of(context).padding.top + 20,
          right: 20,
          left: 20,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        duration: const Duration(seconds: 3),
      ),
    );
  }
}
