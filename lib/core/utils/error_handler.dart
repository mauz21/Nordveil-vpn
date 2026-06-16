import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_dimensions.dart';
import '../constants/app_text_styles.dart';

/// Centralized UI error presentation utilities.
abstract final class ErrorHandler {
  static OverlayEntry? _currentEntry;

  /// Shows a custom dismissible overlay snackbar above the shell navigation.
  static void showOverlaySnackBar(
    BuildContext context, {
    required String message,
    IconData icon = Icons.info_outline_rounded,
    Duration duration = const Duration(seconds: 3),
  }) {
    _currentEntry?.remove();
    final overlay = Overlay.maybeOf(context);
    if (overlay == null) {
      return;
    }

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _OverlaySnackBar(
        message: message,
        icon: icon,
        onDismissed: () {
          entry.remove();
          if (_currentEntry == entry) {
            _currentEntry = null;
          }
        },
      ),
    );

    _currentEntry = entry;
    overlay.insert(entry);
    Future<void>.delayed(duration, () {
      if (_currentEntry == entry) {
        entry.remove();
        _currentEntry = null;
      }
    });
  }
}

class _OverlaySnackBar extends StatefulWidget {
  const _OverlaySnackBar({
    required this.message,
    required this.icon,
    required this.onDismissed,
  });

  final String message;
  final IconData icon;
  final VoidCallback onDismissed;

  @override
  State<_OverlaySnackBar> createState() => _OverlaySnackBarState();
}

class _OverlaySnackBarState extends State<_OverlaySnackBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _offset;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );
    _offset = Tween(
      begin: const Offset(0, 1.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 18,
      right: 18,
      bottom: 104,
      child: SafeArea(
        child: SlideTransition(
          position: _offset,
          child: Dismissible(
            key: ValueKey(widget.message),
            direction: DismissDirection.down,
            onDismissed: (_) => widget.onDismissed(),
            child: Material(
              color: AppColors.transparent,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surfaceElevated,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
                  border: Border.all(color: AppColors.cardBorder),
                  boxShadow: AppDimensions.shadowMd,
                ),
                child: Row(
                  children: [
                    Icon(widget.icon, color: AppColors.primaryLight),
                    const SizedBox(width: 12),
                    Expanded(
                      child:
                          Text(widget.message, style: AppTextStyles.bodyMedium),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
