import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Shared spacing, radius, size, and shadow tokens.
abstract final class AppDimensions {
  static const double spacing2 = 2;
  static const double spacing4 = 4;
  static const double spacing6 = 6;
  static const double spacing8 = 8;
  static const double spacing10 = 10;
  static const double spacing12 = 12;
  static const double spacing16 = 16;
  static const double spacing20 = 20;
  static const double spacing24 = 24;
  static const double spacing32 = 32;
  static const double spacing40 = 40;
  static const double spacing48 = 48;
  static const double spacing64 = 64;

  static const double radiusXs = 6;
  static const double radiusSm = 8;
  static const double radiusMd = 12;
  static const double radiusLg = 16;
  static const double radiusXl = 24;
  static const double radiusPill = 999;

  static const double iconXs = 14;
  static const double iconSm = 18;
  static const double iconMd = 22;
  static const double iconLg = 28;
  static const double iconXl = 36;

  static const double strokeThin = 1;
  static const double strokeMedium = 1.5;
  static const double strokeThick = 2;

  static const double buttonHeight = 52;
  static const double inputHeight = 54;
  static const double bottomNavHeight = 72;
  static const double appBarHeight = 64;
  static const double maxContentWidth = 720;

  static const EdgeInsets screenPadding = EdgeInsets.all(spacing24);
  static const EdgeInsets cardPadding = EdgeInsets.all(spacing20);
  static const EdgeInsets buttonPadding = EdgeInsets.symmetric(
    horizontal: spacing20,
    vertical: spacing14,
  );
  static const EdgeInsets inputPadding = EdgeInsets.symmetric(
    horizontal: spacing16,
    vertical: spacing16,
  );

  static const double spacing14 = 14;

  static const List<BoxShadow> shadowSm = [
    BoxShadow(
      color: Color(0x33000000),
      blurRadius: 12,
      offset: Offset(0, 6),
    ),
  ];

  static const List<BoxShadow> shadowMd = [
    BoxShadow(
      color: Color(0x40000000),
      blurRadius: 24,
      offset: Offset(0, 14),
    ),
  ];

  static const List<BoxShadow> primaryGlow = [
    BoxShadow(
      color: Color(0x665B5FEF),
      blurRadius: 28,
      offset: Offset(0, 12),
    ),
  ];

  static const List<BoxShadow> connectedGlow = [
    BoxShadow(
      color: Color(0x5500D4AA),
      blurRadius: 30,
      offset: Offset(0, 12),
    ),
  ];

  /// Creates a standard dark surface decoration.
  static BoxDecoration surfaceDecoration({
    double radius = radiusMd,
    List<BoxShadow> boxShadow = shadowSm,
  }) {
    return BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: AppColors.cardBorder),
      boxShadow: boxShadow,
    );
  }
}
