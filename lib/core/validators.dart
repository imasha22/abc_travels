/// Form validators. Each returns an error message, or null when valid.
class Validators {
  Validators._();

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Email is required';
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v);
    return ok ? null : 'Enter a valid email address';
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  static String? tripName(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Trip name is required';
    if (v.length < 3) return 'Use at least 3 characters';
    if (v.length > 40) return 'Keep it under 40 characters';
    return null;
  }
}