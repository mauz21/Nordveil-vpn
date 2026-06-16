/// Convenience formatting helpers for strings.
extension StringExtensions on String {
  /// Converts a space-separated string to title case.
  String get titleCase {
    if (isEmpty) {
      return this;
    }

    return split(' ')
        .where((word) => word.isNotEmpty)
        .map((word) => '${word[0].toUpperCase()}${word.substring(1)}')
        .join(' ');
  }
}
