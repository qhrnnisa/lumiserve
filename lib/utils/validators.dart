/// Form validators shared by the sign-up, login and service pages.
/// Each returns `null` when the value is valid, or an error message.
class Validators {
  Validators._();

  static final RegExp _emailPattern =
      RegExp(r'^[\w.+-]+@[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)*\.[A-Za-z]{2,}$');

  static String? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Email is required';
    if (!_emailPattern.hasMatch(text)) {
      return 'Enter a valid email address (e.g. name@example.com)';
    }
    return null;
  }

  /// Rules for a NEW password (sign-up).
  static String? password(String? value) {
    final text = value ?? '';
    if (text.isEmpty) return 'Password is required';
    if (text.length < 8) return 'Password must be at least 8 characters';
    if (!RegExp(r'[A-Za-z]').hasMatch(text)) {
      return 'Password must contain at least one letter';
    }
    if (!RegExp(r'\d').hasMatch(text)) {
      return 'Password must contain at least one number';
    }
    return null;
  }

  /// Login only checks that a password was typed; Firebase checks the rest.
  static String? loginPassword(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if (value == null || value.isEmpty) return 'Please confirm your password';
    if (value != original) return 'Passwords do not match';
    return null;
  }

  static String? requiredText(
    String? value,
    String fieldName, {
    int min = 1,
    int max = 1000,
  }) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return '$fieldName is required';
    if (text.length < min) {
      return '$fieldName must be at least $min characters';
    }
    if (text.length > max) {
      return '$fieldName must be at most $max characters';
    }
    return null;
  }
}
