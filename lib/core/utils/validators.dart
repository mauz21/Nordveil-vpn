/// Form validation helpers shared across presentation code.
abstract final class Validators {
  /// Returns true when [value] looks like a valid email address.
  static bool isValidEmail(String value) {
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value);
  }
}
