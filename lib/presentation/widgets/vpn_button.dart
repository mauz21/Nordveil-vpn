import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../data/models/vpn_status_model.dart';

/// Animated circular VPN power button used on the home screen.
class VpnButton extends StatefulWidget {
  /// Creates a VPN button for the supplied connection [state].
  const VpnButton({
    required this.state,
    required this.onTap,
    super.key,
    this.size = 180,
  });

  final VpnConnectionState state;
  final VoidCallback onTap;
  final double size;

  @override
  State<VpnButton> createState() => _VpnButtonState();
}

class _VpnButtonState extends State<VpnButton> with TickerProviderStateMixin {
  late final AnimationController _ringController;
  late final AnimationController _pulseController;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _ringController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
    _syncAnimations();
  }

  @override
  void didUpdateWidget(covariant VpnButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state != widget.state) {
      _syncAnimations();
    }
  }

  @override
  void dispose() {
    _ringController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isConnected = widget.state == VpnConnectionState.connected;
    final isConnecting = widget.state == VpnConnectionState.connecting;
    final accent = isConnected ? AppColors.success : AppColors.primary;
    final middleSize = widget.size * 0.80;
    final innerSize = widget.size * 0.60;

    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: Listenable.merge([_ringController, _pulseController]),
        builder: (context, child) {
          final pulse = isConnected || isConnecting
              ? 1 + (_pulseController.value * 0.06)
              : 1.0;

          return AnimatedScale(
            duration: const Duration(milliseconds: 140),
            curve: _pressed ? Curves.easeOut : Curves.elasticOut,
            scale: (_pressed ? 0.95 : 1) * pulse,
            child: GestureDetector(
              onTap: widget.onTap,
              onTapDown: (_) => setState(() => _pressed = true),
              onTapUp: (_) => setState(() => _pressed = false),
              onTapCancel: () => setState(() => _pressed = false),
              child: SizedBox.square(
                dimension: widget.size,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Transform.rotate(
                      angle: isConnecting
                          ? _ringController.value * math.pi * 2
                          : 0,
                      child: CustomPaint(
                        size: Size.square(widget.size),
                        painter: _ConnectionRingPainter(
                          color: accent,
                          isActive: isConnected || isConnecting,
                        ),
                      ),
                    ),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 400),
                      width: middleSize,
                      height: middleSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.background,
                        boxShadow: [
                          BoxShadow(
                            color: accent.withValues(
                              alpha: isConnected || isConnecting ? 0.42 : 0.22,
                            ),
                            blurRadius: isConnected || isConnecting ? 44 : 24,
                            spreadRadius: isConnected || isConnecting ? 6 : 0,
                          ),
                        ],
                        border: Border.all(
                          color: accent.withValues(alpha: 0.65),
                          width: 1.4,
                        ),
                      ),
                    ),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 400),
                      width: innerSize,
                      height: innerSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.surface,
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 400),
                        child: Icon(
                          Icons.power_settings_new_rounded,
                          key: ValueKey(widget.state),
                          size: widget.size * 0.24,
                          color: accent,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _syncAnimations() {
    if (widget.state == VpnConnectionState.connecting) {
      _ringController.repeat();
      _pulseController.repeat(reverse: true);
      return;
    }

    _ringController.stop();
    if (widget.state == VpnConnectionState.connected) {
      _pulseController.repeat(reverse: true);
    } else {
      _pulseController
        ..stop()
        ..value = 0;
    }
  }
}

class _ConnectionRingPainter extends CustomPainter {
  const _ConnectionRingPainter({
    required this.color,
    required this.isActive,
  });

  final Color color;
  final bool isActive;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final center = size.center(Offset.zero);
    final radius = size.width / 2;
    final basePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = AppColors.cardBorder;

    canvas
      ..drawCircle(center, radius - 5, basePaint)
      ..drawCircle(center, radius - 19, basePaint..strokeWidth = 1.2);

    final gradientPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3.5
      ..shader = SweepGradient(
        colors: [
          color.withValues(alpha: 0.10),
          color.withValues(alpha: 0.95),
          AppColors.primaryLight.withValues(alpha: 0.55),
          color.withValues(alpha: 0.10),
        ],
      ).createShader(rect);

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius - 5),
      -math.pi / 2,
      isActive ? math.pi * 1.45 : math.pi * 1.2,
      false,
      gradientPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ConnectionRingPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.isActive != isActive;
  }
}
