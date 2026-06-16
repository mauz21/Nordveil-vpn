import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/router/app_router.dart';
import '../../../core/utils/error_handler.dart';
import '../../../data/models/server_model.dart';
import '../../../data/models/vpn_status_model.dart';
import '../../blocs/server/server_bloc.dart';
import '../../blocs/vpn/vpn_bloc.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/vpn_button.dart';

/// Main VPN dashboard with connection control, server summary, and stats.
class HomeScreen extends StatefulWidget {
  /// Creates the home screen.
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late final AnimationController _particleController;
  String? _vpnErrorMessage;

  @override
  void initState() {
    super.initState();
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    )..repeat();
  }

  @override
  void dispose() {
    _particleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<VpnBloc, VpnState>(
      listenWhen: (previous, current) =>
          previous.status.state != current.status.state || current is VpnError,
      listener: (context, state) {
        if (state is VpnError) {
          setState(() {
            _vpnErrorMessage = state.message ?? 'VPN connection failed';
          });
        } else if (state.status.state != VpnConnectionState.error) {
          setState(() => _vpnErrorMessage = null);
        }
      },
      child: BlocBuilder<VpnBloc, VpnState>(
        builder: (context, vpnState) {
          return Scaffold(
            backgroundColor: AppColors.background,
            body: Stack(
              children: [
                const _HeaderGradient(),
                Positioned.fill(
                  child: AnimatedBuilder(
                    animation: _particleController,
                    builder: (context, _) {
                      return CustomPaint(
                        painter: _ParticlePainter(_particleController.value),
                      );
                    },
                  ),
                ),
                SafeArea(
                  bottom: false,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return BlocBuilder<ServerBloc, ServerState>(
                        builder: (context, serverState) {
                          final server = _activeServer(vpnState, serverState);
                          return SingleChildScrollView(
                            physics: const BouncingScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(24, 18, 24, 104),
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                minHeight: constraints.maxHeight - 122,
                              ),
                              child: Column(
                                children: [
                                  SizedBox(
                                    height: constraints.maxHeight * 0.33,
                                    child: _StatusHeader(
                                      status: vpnState.status,
                                      onCopyIp: () =>
                                          _copyIp(context, vpnState.status),
                                    ),
                                  ),
                                  _VpnErrorCard(
                                    message: _vpnErrorMessage,
                                    onDismissed: () {
                                      setState(() => _vpnErrorMessage = null);
                                    },
                                  ),
                                  VpnButton(
                                    state: vpnState.status.state,
                                    size: _buttonSize(constraints.maxWidth),
                                    onTap: () => _handleConnectionTap(
                                      context,
                                      vpnState,
                                      server,
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  _ConnectionLabel(
                                    state: vpnState.status.state,
                                  ),
                                  const SizedBox(height: 24),
                                  AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 400),
                                    switchInCurve: Curves.easeOutCubic,
                                    switchOutCurve: Curves.easeInCubic,
                                    child: server == null
                                        ? const _ServerLoadingCard()
                                        : _ConnectedServerCard(
                                            key: ValueKey(server.id),
                                            server: server,
                                            onChangeServer: () {
                                              context.go(AppRoutes.servers);
                                            },
                                          ),
                                  ),
                                  _ConnectedStats(status: vpnState.status),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  ServerModel? _activeServer(VpnState vpnState, ServerState serverState) {
    if (vpnState.status.connectedServer != null) {
      return vpnState.status.connectedServer;
    }

    if (serverState is! ServerLoaded || serverState.filteredServers.isEmpty) {
      return null;
    }

    return serverState.selectedServer ??
        serverState.filteredServers.firstWhere(
          (server) => server.isRecommended,
          orElse: () => serverState.filteredServers.first,
        );
  }

  void _handleConnectionTap(
    BuildContext context,
    VpnState vpnState,
    ServerModel? server,
  ) {
    switch (vpnState.status.state) {
      case VpnConnectionState.disconnected:
      case VpnConnectionState.error:
        if (server != null) {
          context.read<VpnBloc>().add(ConnectVpn(server));
        }
      case VpnConnectionState.connected:
        context.read<VpnBloc>().add(const DisconnectVpn());
      case VpnConnectionState.connecting:
      case VpnConnectionState.disconnecting:
        break;
    }
  }

  Future<void> _copyIp(BuildContext context, VpnStatusModel status) async {
    if (status.currentIp.isEmpty) {
      return;
    }

    await Clipboard.setData(ClipboardData(text: status.currentIp));
    if (!context.mounted) {
      return;
    }

    ErrorHandler.showOverlaySnackBar(
      context,
      message: 'IP address copied',
      icon: Icons.copy_rounded,
    );
  }

  double _buttonSize(double width) {
    if (width <= 360) {
      return 158;
    }
    if (width <= 390) {
      return 172;
    }
    return 180;
  }
}

class _HeaderGradient extends StatelessWidget {
  const _HeaderGradient();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: Container(
        height: MediaQuery.sizeOf(context).height * 0.42,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFF7FAF8),
              Color(0xFFEAF2EE),
              Color(0x00F7FAF8),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusHeader extends StatelessWidget {
  const _StatusHeader({
    required this.status,
    required this.onCopyIp,
  });

  final VpnStatusModel status;
  final VoidCallback onCopyIp;

  @override
  Widget build(BuildContext context) {
    final ipAddress =
        status.currentIp.isEmpty ? '103.88.72.104' : status.currentIp;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            SvgPicture.asset(
              'assets/icons/nordveil_mark.svg',
              width: 36,
              height: 36,
            ),
            const SizedBox(width: 10),
            Text('NordVeil', style: AppTextStyles.headlineLarge),
            const Spacer(),
            IconButton(
              onPressed: () => context.push(AppRoutes.account),
              style: IconButton.styleFrom(
                backgroundColor: AppColors.surfaceElevated,
                shape: const CircleBorder(
                  side: BorderSide(color: AppColors.cardBorder),
                ),
              ),
              icon: const Icon(Icons.person_rounded),
            ),
          ],
        ),
        const Spacer(),
        StatusBadge(state: status.state),
        const SizedBox(height: 16),
        Text(
          'Current IP',
          style: AppTextStyles.bodySmall.copyWith(color: AppColors.textMuted),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Text(
              ipAddress,
              style: AppTextStyles.monoSmall.copyWith(
                color: AppColors.textPrimary,
                fontSize: 14,
              ),
            ),
            const SizedBox(width: 8),
            InkWell(
              onTap: onCopyIp,
              borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
              child: const Padding(
                padding: EdgeInsets.all(4),
                child: Icon(
                  Icons.copy_rounded,
                  color: AppColors.textSecondary,
                  size: 16,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ConnectionLabel extends StatelessWidget {
  const _ConnectionLabel({required this.state});

  final VpnConnectionState state;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      child: Text(
        _buttonLabel(state),
        key: ValueKey(state),
        style: AppTextStyles.titleLarge.copyWith(
          color: state == VpnConnectionState.connected
              ? AppColors.success
              : AppColors.textPrimary,
        ),
      ),
    );
  }
}

class _VpnErrorCard extends StatelessWidget {
  const _VpnErrorCard({
    required this.message,
    required this.onDismissed,
  });

  final String? message;
  final VoidCallback onDismissed;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 260),
      switchInCurve: Curves.easeOutCubic,
      child: message == null
          ? const SizedBox.shrink()
          : Padding(
              key: const ValueKey('vpn-error-card'),
              padding: const EdgeInsets.only(bottom: 14),
              child: Dismissible(
                key: ValueKey(message),
                direction: DismissDirection.horizontal,
                onDismissed: (_) => onDismissed(),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
                    border: Border.all(
                      color: AppColors.error.withValues(alpha: 0.32),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        color: AppColors.error,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          message!,
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: onDismissed,
                        icon: const Icon(Icons.close_rounded, size: 18),
                        color: AppColors.textSecondary,
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}

class _ConnectedServerCard extends StatelessWidget {
  const _ConnectedServerCard({
    required this.server,
    required this.onChangeServer,
    super.key,
  });

  final ServerModel server;
  final VoidCallback onChangeServer;

  @override
  Widget build(BuildContext context) {
    final loadColor = _loadColor(server.serverLoad);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 16 * (1 - value)),
            child: child,
          ),
        );
      },
      child: GlassCard(
        onTap: onChangeServer,
        padding: const EdgeInsets.all(18),
        radius: AppDimensions.radiusXl,
        child: Column(
          children: [
            Row(
              children: [
                Text(
                  server.flagEmoji,
                  style: const TextStyle(fontSize: 28),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        server.countryName,
                        style: AppTextStyles.titleLarge,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${server.cityName} - ${server.protocol.label}',
                        style: AppTextStyles.bodySmall,
                      ),
                    ],
                  ),
                ),
                _PingBadge(ping: server.ping),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius:
                        BorderRadius.circular(AppDimensions.radiusPill),
                    child: LinearProgressIndicator(
                      value: server.serverLoad / 100,
                      minHeight: 5,
                      color: loadColor,
                      backgroundColor: AppColors.surfaceElevated,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '${server.serverLoad}% load',
                  style: AppTextStyles.monoSmall.copyWith(color: loadColor),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: onChangeServer,
                iconAlignment: IconAlignment.end,
                icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                label: const Text('Change Server'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ServerLoadingCard extends StatelessWidget {
  const _ServerLoadingCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: AppDimensions.surfaceDecoration(
        radius: AppDimensions.radiusXl,
      ),
      child: Row(
        children: [
          const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          const SizedBox(width: 14),
          Text('Finding best server', style: AppTextStyles.titleMedium),
        ],
      ),
    );
  }
}

class _PingBadge extends StatelessWidget {
  const _PingBadge({required this.ping});

  final int ping;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Text(
        '${ping}ms',
        style: AppTextStyles.monoSmall.copyWith(color: AppColors.textPrimary),
      ),
    );
  }
}

class _ConnectedStats extends StatelessWidget {
  const _ConnectedStats({required this.status});

  final VpnStatusModel status;

  @override
  Widget build(BuildContext context) {
    final visible = status.state == VpnConnectionState.connected;
    final seconds = math.max(status.sessionDuration.inSeconds, 1);
    final download = (status.bytesDownloaded / seconds) / (1024 * 1024);
    final upload = (status.bytesUploaded / seconds) / (1024 * 1024);

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 450),
      switchInCurve: Curves.easeOutCubic,
      child: !visible
          ? const SizedBox.shrink()
          : Padding(
              key: const ValueKey('connected-stats'),
              padding: const EdgeInsets.only(top: 18),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 24, end: 0),
                duration: const Duration(milliseconds: 450),
                curve: Curves.easeOutCubic,
                builder: (context, offset, child) {
                  return Transform.translate(
                    offset: Offset(0, offset),
                    child: Opacity(
                      opacity: 1 - (offset / 24),
                      child: child,
                    ),
                  );
                },
                child: Row(
                  children: [
                    Expanded(
                      child: _SpeedCard(
                        icon: Icons.arrow_downward_rounded,
                        label: 'Download',
                        value: download,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _SpeedCard(
                        icon: Icons.arrow_upward_rounded,
                        label: 'Upload',
                        value: upload,
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class _SpeedCard extends StatelessWidget {
  const _SpeedCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final double value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppDimensions.surfaceDecoration(
        radius: AppDimensions.radiusLg,
        boxShadow: AppDimensions.shadowSm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primaryLight, size: 20),
          const SizedBox(height: 12),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: value),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            builder: (context, animatedValue, _) {
              return Text(
                '${animatedValue.toStringAsFixed(1)} MB/s',
                style: AppTextStyles.monoData,
              );
            },
          ),
          const SizedBox(height: 4),
          Text('$label avg', style: AppTextStyles.bodySmall),
        ],
      ),
    );
  }
}

class _ParticlePainter extends CustomPainter {
  const _ParticlePainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    for (var i = 0; i < 18; i++) {
      final seed = i + 1;
      final x = ((seed * 71) % 100) / 100 * size.width;
      final baseY = ((seed * 43) % 100) / 100 * size.height;
      final drift = math.sin((progress * math.pi * 2) + seed) * 10;
      final y = (baseY + (progress * 28 * (seed.isEven ? 1 : -1))) %
          math.max(size.height, 1);
      final radius = 1.1 + (seed % 4) * 0.45;
      final opacity = 0.08 + (seed % 5) * 0.018;

      paint.color = AppColors.primaryLight.withValues(alpha: opacity);
      canvas.drawCircle(Offset(x + drift, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ParticlePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

String _buttonLabel(VpnConnectionState state) {
  return switch (state) {
    VpnConnectionState.connected => 'Connected',
    VpnConnectionState.connecting => 'Connecting...',
    VpnConnectionState.disconnecting => 'Disconnecting...',
    VpnConnectionState.error => 'Tap to Retry',
    VpnConnectionState.disconnected => 'Tap to Connect',
  };
}

Color _loadColor(int load) {
  if (load < 50) {
    return AppColors.success;
  }
  if (load < 75) {
    return AppColors.warning;
  }
  return AppColors.error;
}
