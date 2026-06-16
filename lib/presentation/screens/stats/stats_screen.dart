import 'dart:math' as math;
import 'dart:ui';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../data/models/server_model.dart';
import '../../../data/models/vpn_status_model.dart';
import '../../blocs/server/server_bloc.dart';
import '../../blocs/vpn/vpn_bloc.dart';
import '../../widgets/section_header.dart';

enum _DateRange { today, week, month }

/// Analytics screen for usage totals, charts, history, and protocol mix.
class StatsScreen extends StatefulWidget {
  /// Creates the stats screen.
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _chartController;
  _DateRange _range = _DateRange.week;
  int _visibleHistoryCount = 5;

  @override
  void initState() {
    super.initState();
    _chartController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    )..forward();
  }

  @override
  void dispose() {
    _chartController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: BlocBuilder<VpnBloc, VpnState>(
          builder: (context, vpnState) {
            return BlocBuilder<ServerBloc, ServerState>(
              builder: (context, serverState) {
                final servers = _serversFromState(serverState);
                final sessions = _sessionsForRange(
                  _mockSessions(servers, vpnState.status),
                );
                final summary = _StatsSummary.fromSessions(
                  sessions,
                  vpnState.status,
                );
                final chartPoints = _chartPointsForRange(sessions);

                return CustomScrollView(
                  physics: const BouncingScrollPhysics(),
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(24, 18, 24, 0),
                      sliver: SliverToBoxAdapter(
                        child: _StatsHeader(
                          range: _range,
                          onRangeChanged: (range) {
                            setState(() {
                              _range = range;
                              _visibleHistoryCount = 5;
                            });
                            _chartController.forward(from: 0);
                          },
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                      sliver: SliverGrid.count(
                        crossAxisCount: 2,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 1.12,
                        children: [
                          _StatCard(
                            icon: Icons.cloud_download_rounded,
                            value: summary.dataGb,
                            valueSuffix: 'GB',
                            label: 'Total Data Used',
                          ),
                          _StatCard(
                            icon: Icons.timer_rounded,
                            value: summary.formattedDuration,
                            label: 'Session Time',
                          ),
                          _StatCard(
                            icon: Icons.public_rounded,
                            value: summary.serverCount.toString(),
                            label: 'Servers Connected',
                          ),
                          _StatCard(
                            icon: Icons.speed_rounded,
                            value: '${summary.avgPing}',
                            valueSuffix: 'ms',
                            label: 'Avg Ping',
                          ),
                        ],
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(24, 18, 24, 0),
                      sliver: SliverToBoxAdapter(
                        child: _UsageChartCard(
                          animation: _chartController,
                          points: chartPoints,
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(24, 18, 24, 0),
                      sliver: SliverToBoxAdapter(
                        child: _ProtocolDistribution(
                          sessions: sessions,
                        ),
                      ),
                    ),
                    const SliverPadding(
                      padding: EdgeInsets.fromLTRB(24, 26, 24, 12),
                      sliver: SliverToBoxAdapter(
                        child: SectionHeader(title: 'Recent Sessions'),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 0),
                      sliver: SliverList.separated(
                        itemCount:
                            math.min(_visibleHistoryCount, sessions.length),
                        separatorBuilder: (_, __) =>
                            const Divider(height: 1, color: AppColors.divider),
                        itemBuilder: (context, index) {
                          return _HistoryRow(
                            session: sessions[index],
                            isAlternate: index.isOdd,
                          );
                        },
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(24, 16, 24, 34),
                      sliver: SliverToBoxAdapter(
                        child: OutlinedButton(
                          onPressed: _visibleHistoryCount >= sessions.length
                              ? null
                              : () {
                                  setState(() {
                                    _visibleHistoryCount += 4;
                                  });
                                },
                          child: Text(
                            _visibleHistoryCount >= sessions.length
                                ? 'All sessions loaded'
                                : 'Load more',
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  List<ServerModel> _serversFromState(ServerState state) {
    if (state is ServerLoaded && state.allServers.isNotEmpty) {
      return state.allServers;
    }

    return const [
      ServerModel(
        id: 'us-nyc-01',
        countryName: 'United States',
        countryCode: 'US',
        cityName: 'New York',
        flagEmoji: 'US',
        serverLoad: 42,
        ping: 36,
        isPremium: false,
        isRecommended: true,
        protocol: VpnProtocol.wireGuard,
        ipAddress: '104.21.44.12',
        serverGroup: 'americas',
      ),
      ServerModel(
        id: 'de-fra-01',
        countryName: 'Germany',
        countryCode: 'DE',
        cityName: 'Frankfurt',
        flagEmoji: 'DE',
        serverLoad: 34,
        ping: 58,
        isPremium: true,
        isRecommended: true,
        protocol: VpnProtocol.openVpn,
        ipAddress: '188.34.178.51',
        serverGroup: 'europe',
      ),
      ServerModel(
        id: 'sg-sin-01',
        countryName: 'Singapore',
        countryCode: 'SG',
        cityName: 'Singapore',
        flagEmoji: 'SG',
        serverLoad: 63,
        ping: 86,
        isPremium: true,
        isRecommended: false,
        protocol: VpnProtocol.ikev2,
        ipAddress: '172.67.211.81',
        serverGroup: 'asia-pacific',
      ),
    ];
  }

  List<_SessionRecord> _sessionsForRange(List<_SessionRecord> sessions) {
    final cutoff = switch (_range) {
      _DateRange.today => DateTime.now().subtract(const Duration(days: 1)),
      _DateRange.week => DateTime.now().subtract(const Duration(days: 7)),
      _DateRange.month => DateTime.now().subtract(const Duration(days: 30)),
    };

    return sessions
        .where((session) => session.startedAt.isAfter(cutoff))
        .toList();
  }

  List<_ChartPoint> _chartPointsForRange(List<_SessionRecord> sessions) {
    final ordered = sessions.reversed.toList();
    return List.generate(ordered.length, (index) {
      final session = ordered[index];
      return _ChartPoint(
        x: index.toDouble(),
        downloadGb: session.downloadGb,
        uploadGb: session.uploadGb,
      );
    });
  }
}

class _StatsHeader extends StatelessWidget {
  const _StatsHeader({
    required this.range,
    required this.onRangeChanged,
  });

  final _DateRange range;
  final ValueChanged<_DateRange> onRangeChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Usage & Stats', style: AppTextStyles.displayMedium),
        const SizedBox(height: 18),
        SegmentedButton<_DateRange>(
          segments: const [
            ButtonSegment(value: _DateRange.today, label: Text('Today')),
            ButtonSegment(value: _DateRange.week, label: Text('Week')),
            ButtonSegment(value: _DateRange.month, label: Text('Month')),
          ],
          selected: {range},
          onSelectionChanged: (selection) => onRangeChanged(selection.first),
          style: ButtonStyle(
            backgroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return AppColors.primary.withValues(alpha: 0.22);
              }
              return AppColors.surfaceElevated;
            }),
            foregroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return AppColors.primaryLight;
              }
              return AppColors.textSecondary;
            }),
            side: WidgetStateProperty.all(
              const BorderSide(color: AppColors.cardBorder),
            ),
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    this.valueSuffix,
  });

  final IconData icon;
  final String value;
  final String label;
  final String? valueSuffix;

  @override
  Widget build(BuildContext context) {
    return _GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primaryLight, size: 22),
          const Spacer(),
          Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(value, style: AppTextStyles.monoData),
                  if (valueSuffix != null) ...[
                    const SizedBox(width: 4),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Text(valueSuffix!, style: AppTextStyles.bodySmall),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}

class _UsageChartCard extends StatelessWidget {
  const _UsageChartCard({
    required this.animation,
    required this.points,
  });

  final Animation<double> animation;
  final List<_ChartPoint> points;

  @override
  Widget build(BuildContext context) {
    return _GlassCard(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Usage Over Time', style: AppTextStyles.headlineMedium),
              const Spacer(),
              const _ChartLegend(color: AppColors.success, label: 'Download'),
              const SizedBox(width: 12),
              const _ChartLegend(
                color: AppColors.primaryLight,
                label: 'Upload',
              ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 220,
            child: AnimatedBuilder(
              animation: animation,
              builder: (context, _) {
                final downloadSpots = points
                    .map(
                      (point) => FlSpot(
                        point.x,
                        point.downloadGb * animation.value,
                      ),
                    )
                    .toList();
                final uploadSpots = points
                    .map(
                      (point) => FlSpot(
                        point.x,
                        point.uploadGb * animation.value,
                      ),
                    )
                    .toList();
                final maxY = math.max(
                  1.0,
                  points
                          .map((point) => point.downloadGb)
                          .fold<double>(0, math.max) *
                      1.25,
                );

                return LineChart(
                  LineChartData(
                    minX: 0,
                    maxX: math.max(points.length - 1, 1).toDouble(),
                    minY: 0,
                    maxY: maxY,
                    gridData: FlGridData(
                      drawVerticalLine: false,
                      horizontalInterval: maxY / 4,
                      getDrawingHorizontalLine: (value) {
                        return FlLine(
                          color: AppColors.divider.withValues(alpha: 0.55),
                          strokeWidth: 1,
                        );
                      },
                    ),
                    titlesData: const FlTitlesData(
                      leftTitles: AxisTitles(),
                      topTitles: AxisTitles(),
                      rightTitles: AxisTitles(),
                      bottomTitles: AxisTitles(),
                    ),
                    borderData: FlBorderData(show: false),
                    lineTouchData: LineTouchData(
                      handleBuiltInTouches: true,
                      touchTooltipData: LineTouchTooltipData(
                        getTooltipColor: (_) => AppColors.surfaceElevated,
                        tooltipRoundedRadius: 12,
                        getTooltipItems: (spots) {
                          return spots.map((spot) {
                            final isDownload = spot.barIndex == 0;
                            return LineTooltipItem(
                              '${isDownload ? 'Down' : 'Up'} ${spot.y.toStringAsFixed(2)} GB',
                              AppTextStyles.monoSmall.copyWith(
                                color: isDownload
                                    ? AppColors.success
                                    : AppColors.primaryLight,
                              ),
                            );
                          }).toList();
                        },
                      ),
                    ),
                    lineBarsData: [
                      _line(downloadSpots, AppColors.success),
                      _line(uploadSpots, AppColors.primaryLight),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  LineChartBarData _line(List<FlSpot> spots, Color color) {
    return LineChartBarData(
      spots: spots,
      isCurved: true,
      curveSmoothness: 0.28,
      color: color,
      barWidth: 3,
      isStrokeCapRound: true,
      dotData: const FlDotData(show: false),
      belowBarData: BarAreaData(
        show: true,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            color.withValues(alpha: 0.18),
            color.withValues(alpha: 0.00),
          ],
        ),
      ),
    );
  }
}

class _ChartLegend extends StatelessWidget {
  const _ChartLegend({
    required this.color,
    required this.label,
  });

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(label, style: AppTextStyles.bodySmall),
      ],
    );
  }
}

class _ProtocolDistribution extends StatelessWidget {
  const _ProtocolDistribution({required this.sessions});

  final List<_SessionRecord> sessions;

  @override
  Widget build(BuildContext context) {
    final counts = <VpnProtocol, int>{};
    for (final session in sessions) {
      counts.update(
        session.server.protocol,
        (value) => value + 1,
        ifAbsent: () => 1,
      );
    }
    final maxCount = counts.values.fold<int>(1, math.max);

    return _GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Protocol Distribution', style: AppTextStyles.headlineMedium),
          const SizedBox(height: 16),
          ...VpnProtocol.values.map((protocol) {
            final count = counts[protocol] ?? 0;
            final percent = count / maxCount;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  SizedBox(
                    width: 78,
                    child: Text(protocol.label, style: AppTextStyles.bodySmall),
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius:
                          BorderRadius.circular(AppDimensions.radiusPill),
                      child: LinearProgressIndicator(
                        value: percent,
                        minHeight: 8,
                        color: _protocolColor(protocol),
                        backgroundColor: AppColors.surfaceElevated,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text('$count', style: AppTextStyles.monoSmall),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({
    required this.session,
    required this.isAlternate,
  });

  final _SessionRecord session;
  final bool isAlternate;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: isAlternate
            ? AppColors.surfaceElevated.withValues(alpha: 0.28)
            : AppColors.surface.withValues(alpha: 0.08),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.surfaceElevated,
              borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
            ),
            child: Text(
              session.server.flagEmoji,
              style: const TextStyle(fontSize: 18),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${session.server.countryName}, ${session.server.cityName}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  _formatDateTime(session.startedAt),
                  style: AppTextStyles.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _formatDuration(session.duration),
                style: AppTextStyles.monoSmall.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${session.totalGb.toStringAsFixed(2)} GB',
                style: AppTextStyles.bodySmall,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GlassCard extends StatelessWidget {
  const _GlassCard({
    required this.child,
    this.padding = const EdgeInsets.all(18),
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppDimensions.radiusXl),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: AppColors.surface.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(AppDimensions.radiusXl),
            border: Border.all(color: AppColors.cardBorder),
            boxShadow: AppDimensions.shadowSm,
          ),
          child: child,
        ),
      ),
    );
  }
}

class _StatsSummary {
  const _StatsSummary({
    required this.totalBytes,
    required this.totalDuration,
    required this.serverCount,
    required this.avgPing,
  });

  final int totalBytes;
  final Duration totalDuration;
  final int serverCount;
  final int avgPing;

  String get dataGb => (totalBytes / (1024 * 1024 * 1024)).toStringAsFixed(2);

  String get formattedDuration => _formatDuration(totalDuration);

  factory _StatsSummary.fromSessions(
    List<_SessionRecord> sessions,
    VpnStatusModel status,
  ) {
    final totalBytes = sessions.fold<int>(
      status.bytesDownloaded + status.bytesUploaded,
      (total, session) =>
          total + session.bytesDownloaded + session.bytesUploaded,
    );
    final totalDuration = sessions.fold<Duration>(
      status.sessionDuration,
      (total, session) => total + session.duration,
    );
    final serverIds = {
      for (final session in sessions) session.server.id,
      if (status.connectedServer != null) status.connectedServer!.id,
    };
    final pingValues = [
      for (final session in sessions) session.server.ping,
      if (status.connectedServer != null) status.connectedServer!.ping,
    ];
    final avgPing = pingValues.isEmpty
        ? 0
        : (pingValues.reduce((a, b) => a + b) / pingValues.length).round();

    return _StatsSummary(
      totalBytes: totalBytes,
      totalDuration: totalDuration,
      serverCount: serverIds.length,
      avgPing: avgPing,
    );
  }
}

class _SessionRecord {
  const _SessionRecord({
    required this.server,
    required this.startedAt,
    required this.duration,
    required this.bytesDownloaded,
    required this.bytesUploaded,
  });

  final ServerModel server;
  final DateTime startedAt;
  final Duration duration;
  final int bytesDownloaded;
  final int bytesUploaded;

  double get downloadGb => bytesDownloaded / (1024 * 1024 * 1024);

  double get uploadGb => bytesUploaded / (1024 * 1024 * 1024);

  double get totalGb => downloadGb + uploadGb;
}

class _ChartPoint {
  const _ChartPoint({
    required this.x,
    required this.downloadGb,
    required this.uploadGb,
  });

  final double x;
  final double downloadGb;
  final double uploadGb;
}

List<_SessionRecord> _mockSessions(
  List<ServerModel> servers,
  VpnStatusModel status,
) {
  final now = DateTime.now();
  final source = servers.isEmpty
      ? [
          if (status.connectedServer != null) status.connectedServer!,
        ]
      : servers;

  return List.generate(18, (index) {
    final server = source[index % source.length];
    final duration = Duration(
      minutes: 22 + (index * 9) % 85,
      seconds: (index * 17) % 60,
    );
    final downloadMb = 420 + (index * 137) + server.ping * 3;
    final uploadMb = 90 + (index * 41) + server.serverLoad;

    return _SessionRecord(
      server: server,
      startedAt: now.subtract(Duration(hours: 5 + index * 13)),
      duration: duration,
      bytesDownloaded: downloadMb * 1024 * 1024,
      bytesUploaded: uploadMb * 1024 * 1024,
    );
  });
}

String _formatDuration(Duration duration) {
  final hours = duration.inHours;
  final minutes = duration.inMinutes.remainder(60);
  final seconds = duration.inSeconds.remainder(60);

  return '${_twoDigits(hours)}:${_twoDigits(minutes)}:${_twoDigits(seconds)}';
}

String _formatDateTime(DateTime dateTime) {
  final hour = dateTime.hour == 0
      ? 12
      : dateTime.hour > 12
          ? dateTime.hour - 12
          : dateTime.hour;
  final period = dateTime.hour >= 12 ? 'PM' : 'AM';

  return '${dateTime.month}/${dateTime.day} - $hour:${_twoDigits(dateTime.minute)} $period';
}

String _twoDigits(int value) => value.toString().padLeft(2, '0');

Color _protocolColor(VpnProtocol protocol) {
  return switch (protocol) {
    VpnProtocol.openVpn => AppColors.primaryLight,
    VpnProtocol.wireGuard => AppColors.success,
    VpnProtocol.ikev2 => AppColors.warning,
    VpnProtocol.sstp => AppColors.error,
  };
}
