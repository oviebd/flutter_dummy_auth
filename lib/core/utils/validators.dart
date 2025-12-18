/// CORE - Validators
/// 
/// WHAT: Centralized validation logic
/// WHY: Don't put validation in UI - it belongs in business logic layer
/// 
/// Benefits:
/// 1. Reusable: Same validation in UI, Cubit, tests
/// 2. Testable: Easy to unit test validation logic
/// 3. Consistent: Same rules everywhere
/// 4. Maintainable: Change rules in one place
/// 
/// Why NOT in UI?
/// - UI should be "dumb" (just display)
/// - Validation is business logic
/// - Can't reuse in other places (Cubit, API, etc.)

class Validators {
  /// Validate email format
  /// Returns null if valid, error message if invalid
  /// 
  /// Why return String? null = valid, String = error message
  static String? validateEmail(String? email) {
    if (email == null || email.isEmpty) {
      return 'Email is required';
    }

    // Basic email regex pattern
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );

    if (!emailRegex.hasMatch(email)) {
      return 'Please enter a valid email address';
    }

    return null; // Valid
  }

  /// Validate password
  /// Returns null if valid, error message if invalid
  static String? validatePassword(String? password) {
    if (password == null || password.isEmpty) {
      return 'Password is required';
    }

    if (password.length < 6) {
      return 'Password must be at least 6 characters';
    }

    return null; // Valid
  }

  /// Real-time validation helper
  /// Used for showing errors as user types
  /// 
  /// Why this pattern? Allows UI to show errors immediately
  static String? validateField({
    required String? value,
    required String? Function(String?) validator,
  }) {
    if (value == null || value.isEmpty) {
      return null; // Don't show error for empty field (until user tries to submit)
    }
    return validator(value);
  }
}


