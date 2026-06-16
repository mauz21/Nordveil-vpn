import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_text_styles.dart';
import '../../data/models/server_model.dart';

/// Reusable VPN server list tile with ping, load, favorite, and connect UI.
class ServerTile extends StatefulWidget {
  /// Creates a server tile for [server].
  const ServerTile({
    required this.server,
    required this.onConnectPressed,
    super.key,
    this.isCurrent = false,
    this.isFavorite = false,
    this.isRecommended = false,
    this.onFavoritePressed,
    this.onTap,
    this.compact = false,
  });

  final ServerModel server;
  final bool isCurrent;
  final bool isFavorite;
  final bool isRecommended;
  final VoidCallback? onFavoritePressed;
  final VoidCallback onConnectPressed;
  final VoidCallback? onTap;
  final bool compact;

  @override
  State<ServerTile> createState() => _ServerTileState();
}

class _ServerTileState extends State<ServerTile> {
  bool _flash = false;

  @override
  Widget build(BuildContext context) {
    final loadColor = _loadColor(widget.server.serverLoad);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: EdgeInsets.all(widget.compact ? 0 : 14),
      decoration: BoxDecoration(
        color: _backgroundColor,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        border: Border.all(
          color: widget.isCurrent ? AppColors.primary : AppColors.cardBorder,
        ),
      ),
      child: Material(
        color: AppColors.transparent,
        child: InkWell(
          onTap: _handleTap,
          splashColor: AppColors.primary.withValues(alpha: 0.16),
          highlightColor: AppColors.primary.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
          child: Padding(
            padding: EdgeInsets.all(widget.compact ? 14 : 0),
            child: Column(
              children: [
                Row(
                  children: [
                    _Flag(
                      server: widget.server,
                      recommended: widget.isRecommended,
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: _ServerText(server: widget.server)),
                    _PingIndicator(ping: widget.server.ping),
                    if (widget.onFavoritePressed != null) ...[
                      const SizedBox(width: 8),
                      IconButton(
                        onPressed: widget.onFavoritePressed,
                        tooltip: widget.isFavorite
                            ? 'Remove favorite'
                            : 'Add favorite',
                        icon: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          child: Icon(
                            widget.isFavorite
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            key: ValueKey(widget.isFavorite),
                            color: widget.isFavorite
                                ? AppColors.error
                                : AppColors.textMuted,
                            size: 21,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed:
                          widget.isCurrent ? null : widget.onConnectPressed,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(42, 38),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        backgroundColor: widget.isCurrent
                            ? AppColors.primary
                            : AppColors.surfaceElevated,
                        foregroundColor: AppColors.textPrimary,
                        disabledBackgroundColor: AppColors.primary,
                        disabledForegroundColor: AppColors.textPrimary,
                      ),
                      child: widget.isCurrent
                          ? const Icon(Icons.check_rounded, size: 18)
                          : const Text('Connect'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
                  child: LinearProgressIndicator(
                    value: widget.server.serverLoad / 100,
                    minHeight: 4,
                    color: loadColor,
                    backgroundColor: AppColors.surfaceElevated,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color get _backgroundColor {
    if (_flash) {
      return AppColors.primary.withValues(alpha: 0.20);
    }
    if (widget.isCurrent) {
      return AppColors.primary.withValues(alpha: 0.13);
    }
    return AppColors.surface;
  }

  Future<void> _handleTap() async {
    setState(() => _flash = true);
    widget.onTap?.call();
    await Future<void>.delayed(const Duration(milliseconds: 160));
    if (mounted) {
      setState(() => _flash = false);
    }
  }
}

class _Flag extends StatelessWidget {
  const _Flag({
    required this.server,
    required this.recommended,
  });

  final ServerModel server;
  final bool recommended;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          ),
          child: Text(server.flagEmoji, style: const TextStyle(fontSize: 22)),
        ),
        if (recommended)
          const Positioned(
            right: -5,
            top: -5,
            child: Icon(
              Icons.star_rounded,
              size: 16,
              color: Color(0xFFFFC857),
            ),
          ),
      ],
    );
  }
}

class _ServerText extends StatelessWidget {
  const _ServerText({required this.server});

  final ServerModel server;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                server.countryName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.titleLarge,
              ),
            ),
            if (server.isPremium) ...[
              const SizedBox(width: 8),
              const _PremiumBadge(),
            ],
          ],
        ),
        const SizedBox(height: 3),
        Text(
          '${server.cityName} - ${server.protocol.label}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.bodySmall,
        ),
      ],
    );
  }
}

class _PremiumBadge extends StatelessWidget {
  const _PremiumBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.45)),
      ),
      child: Text(
        'PRO',
        style: AppTextStyles.monoSmall.copyWith(
          color: AppColors.warning,
          fontSize: 10,
        ),
      ),
    );
  }
}

class _PingIndicator extends StatelessWidget {
  const _PingIndicator({required this.ping});

  final int ping;

  @override
  Widget build(BuildContext context) {
    final color = _pingColor(ping);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          '${ping}ms',
          style: AppTextStyles.monoSmall.copyWith(color: AppColors.textPrimary),
        ),
      ],
    );
  }
}

Color _pingColor(int ping) {
  if (ping < 50) {
    return AppColors.success;
  }
  if (ping < 100) {
    return AppColors.warning;
  }
  return AppColors.error;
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
