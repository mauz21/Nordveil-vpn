import 'package:flutter/material.dart';

/// Minimal filled primary button wrapper.
class PrimaryButton extends StatelessWidget {
  /// Creates a primary button with a text [label].
  const PrimaryButton({
    required this.label,
    required this.onPressed,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(onPressed: onPressed, child: Text(label));
  }
}
