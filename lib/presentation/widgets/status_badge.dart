import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_text_styles.dart';
import '../../data/models/vpn_status_model.dart';

/// Compact status pill for VPN connection state.
class StatusBadge extends StatelessWidget {
  /// Creates a status badge for [state].
  const StatusBadge({
    required this.state,
    super.key,
  });

  final VpnConnectionState state;

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(state);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
        border: Border.all(color: color.withValues(alpha: 0.32)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: 12),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(_statusLabel(state), style: AppTextStyles.labelLarge),
        ],
      ),
    );
  }
}

String _statusLabel(VpnConnectionState state) {
  return switch (state) {
    VpnConnectionState.connected => 'Connected',
    VpnConnectionState.connecting => 'Connecting',
    VpnConnectionState.disconnecting => 'Disconnecting',
    VpnConnectionState.error => 'Connection Error',
    VpnConnectionState.disconnected => 'Disconnected',
  };
}

Color _statusColor(VpnConnectionState state) {
  return switch (state) {
    VpnConnectionState.connected => AppColors.connected,
    VpnConnectionState.connecting => AppColors.connecting,
    VpnConnectionState.disconnecting => AppColors.connecting,
    VpnConnectionState.error => AppColors.error,
    VpnConnectionState.disconnected => AppColors.disconnected,
  };
}
