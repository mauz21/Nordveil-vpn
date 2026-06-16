import 'dart:ui';

import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';

/// Glassmorphism surface with blur, border, and primary-tinted ripple.
class GlassCard extends StatelessWidget {
  /// Creates a glass card around [child].
  const GlassCard({
    required this.child,
    super.key,
    this.padding = const EdgeInsets.all(18),
    this.radius = AppDimensions.radiusXl,
    this.onTap,
  });

  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Material(
          color: AppColors.surface.withValues(alpha: 0.76),
          borderRadius: BorderRadius.circular(radius),
          child: InkWell(
            onTap: onTap,
            splashColor: AppColors.primary.withValues(alpha: 0.16),
            highlightColor: AppColors.primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(radius),
            child: Container(
              padding: padding,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(radius),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
