class Validators {
  const Validators._();

  static String? requiredText(String? value, {String label = 'This field'}) {
    if (value == null || value.trim().isEmpty) return '$label is required';
    return null;
  }

  static String? email(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Email is required';
    if (!email.contains('@') || !email.contains('.')) {
      return 'Enter a valid email';
    }
    return null;
  }

  static String? password(String? value) {
    if ((value ?? '').length < 6) {
      return 'Use at least 6 characters';
    }
    return null;
  }

  static String? coordinate(String? value, {required bool latitude}) {
    final number = double.tryParse(value ?? '');
    if (number == null) return 'Enter a number';
    final limit = latitude ? 90 : 180;
    if (number < -limit || number > limit) {
      return 'Must be between -$limit and $limit';
    }
    return null;
  }
}
