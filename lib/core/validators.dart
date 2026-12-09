class Validators {
  Validators._();

  static String? name(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Name is required.';
    }
    if (trimmed.length < 2) {
      return 'Name must be at least 2 characters.';
    }
    return null;
  }

  static String? email(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Email is required.';
    }
    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailRegex.hasMatch(trimmed)) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  static String? password(String? value) {
    final raw = value ?? '';
    if (raw.isEmpty) {
      return 'Password is required.';
    }
    if (raw.length < 6) {
      return 'Password must be at least 6 characters.';
    }
    return null;
  }

  static String? requiredField(String? value, String label) {
    if ((value?.trim() ?? '').isEmpty) {
      return '$label is required.';
    }
    return null;
  }
}
