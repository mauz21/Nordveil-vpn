import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';

/// Full-width gradient call-to-action button.
class GradientButton extends StatelessWidget {
  /// Creates a gradient button with optional leading [icon].
  const GradientButton({
    required this.label,
    required this.onPressed,
    super.key,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: AppDimensions.buttonHeight,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: onPressed == null
              ? null
              : const LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryLight],
                ),
          color: onPressed == null ? AppColors.surfaceElevated : null,
          borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
          boxShadow: onPressed == null ? null : AppDimensions.primaryGlow,
        ),
        child: ElevatedButton.icon(
          onPressed: onPressed,
          icon: icon == null ? const SizedBox.shrink() : Icon(icon),
          label: Text(label),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.transparent,
            shadowColor: AppColors.transparent,
          ),
        ),
      ),
    );
  }
}
