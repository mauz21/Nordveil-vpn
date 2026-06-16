import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/router/app_router.dart';
import '../../../core/utils/error_handler.dart';
import '../../../data/models/server_model.dart';
import '../../../data/models/user_model.dart';
import '../../blocs/settings/settings_bloc.dart';
import '../../widgets/section_header.dart';

/// Settings screen for connection, privacy, account, and app preferences.
class SettingsScreen extends StatefulWidget {
  /// Creates the settings screen.
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _dnsController;
  late final Future<PackageInfo> _packageInfo;

  static const UserModel _user = UserModel(
    id: 'user-001',
    email: 'demo@nordveil.com',
    displayName: 'NordVeil User',
    avatarUrl: '',
    plan: UserPlan.free,
    dataUsed: 7 * 1024 * 1024 * 1024,
    dataLimit: 10 * 1024 * 1024 * 1024,
    devicesAllowed: 2,
    devicesConnected: 1,
    expiryDate: null,
  );

  @override
  void initState() {
    super.initState();
    final settings = context.read<SettingsBloc>().state;
    _dnsController = TextEditingController(text: settings.customDnsServer);
    _packageInfo = PackageInfo.fromPlatform();
  }

  @override
  void dispose() {
    _dnsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: BlocBuilder<SettingsBloc, SettingsState>(
          builder: (context, settings) {
            if (_dnsController.text != settings.customDnsServer) {
              _dnsController.text = settings.customDnsServer;
            }

            return ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(24, 18, 24, 34),
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: () => context.pop(),
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                    const SizedBox(width: 8),
                    Text('Settings', style: AppTextStyles.displayMedium),
                  ],
                ),
                const SizedBox(height: 22),
                _Section(
                  title: 'Connection',
                  children: [
                    _SettingsRow(
                      icon: Icons.route_rounded,
                      title: 'Protocol',
                      subtitle: settings.selectedProtocol.label,
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () =>
                          _openProtocolPicker(settings.selectedProtocol),
                    ),
                    _SettingsSwitchRow(
                      icon: Icons.wifi_tethering_rounded,
                      title: 'Auto-Connect',
                      subtitle: 'Connect when untrusted WiFi detected',
                      value: settings.autoConnectEnabled,
                      onChanged: (_) {
                        context
                            .read<SettingsBloc>()
                            .add(const ToggleAutoConnect());
                      },
                    ),
                    _SettingsSwitchRow(
                      icon: Icons.warning_amber_rounded,
                      iconColor: AppColors.warning,
                      title: 'Kill Switch',
                      subtitle: 'Block internet if VPN drops',
                      value: settings.killSwitchEnabled,
                      onChanged: (_) {
                        context
                            .read<SettingsBloc>()
                            .add(const ToggleKillSwitch());
                      },
                    ),
                    _SettingsSwitchRow(
                      icon: Icons.dns_rounded,
                      title: 'DNS Leak Protection',
                      value: settings.dnsLeakProtectionEnabled,
                      onChanged: (_) {
                        context.read<SettingsBloc>().add(const ToggleDnsLeak());
                      },
                    ),
                  ],
                ),
                _Section(
                  title: 'Privacy',
                  children: [
                    _SettingsSwitchRow(
                      icon: Icons.badge_rounded,
                      title: 'Custom DNS',
                      subtitle: settings.customDnsEnabled
                          ? settings.customDnsServer
                          : 'Use NordVeil secure DNS',
                      value: settings.customDnsEnabled,
                      onChanged: (_) {
                        context
                            .read<SettingsBloc>()
                            .add(const ToggleCustomDns());
                      },
                    ),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 260),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      child: settings.customDnsEnabled
                          ? Padding(
                              key: const ValueKey('custom-dns-field'),
                              padding: const EdgeInsets.only(
                                left: 54,
                                right: 2,
                                bottom: 12,
                              ),
                              child: TextField(
                                controller: _dnsController,
                                keyboardType: TextInputType.number,
                                style: AppTextStyles.monoSmall.copyWith(
                                  color: AppColors.textPrimary,
                                  fontSize: 14,
                                ),
                                decoration: const InputDecoration(
                                  hintText: '1.1.1.1',
                                  labelText: 'DNS server IP',
                                ),
                                onChanged: (value) {
                                  context
                                      .read<SettingsBloc>()
                                      .add(UpdateCustomDns(value));
                                },
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                    _SettingsSwitchRow(
                      icon: Icons.security_rounded,
                      title: 'IPv6 Leak Protection',
                      value: settings.ipv6LeakProtectionEnabled,
                      onChanged: (_) {
                        context
                            .read<SettingsBloc>()
                            .add(const ToggleIpv6LeakProtection());
                      },
                    ),
                    _SettingsRow(
                      icon: Icons.call_split_rounded,
                      title: 'Split Tunneling',
                      subtitle: 'Choose which apps bypass VPN',
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => context.push(AppRoutes.splitTunneling),
                    ),
                  ],
                ),
                _Section(
                  title: 'Appearance',
                  children: [
                    _ThemeSelector(),
                    _SettingsRow(
                      icon: Icons.language_rounded,
                      title: 'Language',
                      subtitle: 'English',
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {},
                    ),
                  ],
                ),
                _Section(
                  title: 'Account',
                  children: [
                    const _SubscriptionCard(user: _user),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: () {},
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.error,
                        ),
                        child: const Text('Sign Out'),
                      ),
                    ),
                  ],
                ),
                _Section(
                  title: 'About',
                  children: [
                    FutureBuilder<PackageInfo>(
                      future: _packageInfo,
                      builder: (context, snapshot) {
                        final version = snapshot.hasData
                            ? '${snapshot.data!.version} (${snapshot.data!.buildNumber})'
                            : 'Loading';
                        return _SettingsRow(
                          icon: Icons.info_outline_rounded,
                          title: 'App Version',
                          subtitle: version,
                        );
                      },
                    ),
                    _SettingsRow(
                      icon: Icons.privacy_tip_outlined,
                      title: 'Privacy Policy',
                      trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                      onTap: () => _openUrl('https://nordveil.com/privacy'),
                    ),
                    _SettingsRow(
                      icon: Icons.description_outlined,
                      title: 'Terms of Service',
                      trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                      onTap: () => _openUrl('https://nordveil.com/terms'),
                    ),
                    _SettingsRow(
                      icon: Icons.star_border_rounded,
                      title: 'Rate App',
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => _openUrl('https://nordveil.com/rate'),
                    ),
                    _SettingsRow(
                      icon: Icons.support_agent_rounded,
                      title: 'Contact Support',
                      subtitle: 'support@nordveil.com',
                      trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                      onTap: () => _openUrl('mailto:support@nordveil.com'),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _openProtocolPicker(VpnProtocol currentProtocol) async {
    final selected = await showModalBottomSheet<VpnProtocol>(
      context: context,
      backgroundColor: AppColors.transparent,
      useSafeArea: true,
      builder: (context) {
        return _ProtocolPicker(currentProtocol: currentProtocol);
      },
    );

    if (selected == null || !mounted) {
      return;
    }

    context.read<SettingsBloc>().add(ChangeProtocol(selected));
  }

  Future<void> _openUrl(String value) async {
    final uri = Uri.parse(value);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (!mounted) {
        return;
      }
      ErrorHandler.showOverlaySnackBar(
        context,
        message: 'Could not open $value',
        icon: Icons.link_off_rounded,
      );
    }
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(title: title.toUpperCase()),
          Container(
            decoration: AppDimensions.surfaceDecoration(
              radius: AppDimensions.radiusXl,
              boxShadow: AppDimensions.shadowSm,
            ),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.iconColor,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.radiusXl),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            _IconBubble(icon: icon, color: iconColor),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.titleLarge),
                  if (subtitle != null) ...[
                    const SizedBox(height: 3),
                    Text(subtitle!, style: AppTextStyles.bodySmall),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 12),
              trailing!,
            ],
          ],
        ),
      ),
    );
  }
}

class _SettingsSwitchRow extends StatelessWidget {
  const _SettingsSwitchRow({
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.iconColor,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return _SettingsRow(
      icon: icon,
      title: title,
      subtitle: subtitle,
      iconColor: iconColor,
      trailing: Switch(value: value, onChanged: onChanged),
    );
  }
}

class _IconBubble extends StatelessWidget {
  const _IconBubble({
    required this.icon,
    this.color,
  });

  final IconData icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final iconColor = color ?? AppColors.primaryLight;
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: iconColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
      ),
      child: Icon(icon, color: iconColor, size: 21),
    );
  }
}

class _ProtocolPicker extends StatelessWidget {
  const _ProtocolPicker({required this.currentProtocol});

  final VpnProtocol currentProtocol;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(top: BorderSide(color: AppColors.cardBorder)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
              ),
            ),
          ),
          const SizedBox(height: 22),
          Text('VPN Protocol', style: AppTextStyles.headlineLarge),
          const SizedBox(height: 14),
          ...VpnProtocol.values.map(
            (protocol) => _ProtocolOption(
              protocol: protocol,
              isSelected: protocol == currentProtocol,
              onTap: () => Navigator.of(context).pop(protocol),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProtocolOption extends StatelessWidget {
  const _ProtocolOption({
    required this.protocol,
    required this.isSelected,
    required this.onTap,
  });

  final VpnProtocol protocol;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final recommended = protocol == VpnProtocol.wireGuard;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primary.withValues(alpha: 0.14)
                : AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
            border: Border.all(
              color: isSelected ? AppColors.primaryLight : AppColors.cardBorder,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(protocol.label, style: AppTextStyles.titleLarge),
                        if (recommended) ...[
                          const SizedBox(width: 8),
                          const _ComingSoonChip(label: 'Recommended'),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _protocolDescription(protocol),
                      style: AppTextStyles.bodySmall,
                    ),
                  ],
                ),
              ),
              if (isSelected)
                const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.primaryLight,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ThemeSelector extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const _IconBubble(icon: Icons.palette_rounded),
              const SizedBox(width: 14),
              Text('Theme', style: AppTextStyles.titleLarge),
            ],
          ),
          const SizedBox(height: 14),
          const Row(
            children: [
              Expanded(child: _ThemeChip(label: 'Dark', enabled: true)),
              SizedBox(width: 8),
              Expanded(child: _ThemeChip(label: 'Light', enabled: false)),
              SizedBox(width: 8),
              Expanded(child: _ThemeChip(label: 'System', enabled: false)),
            ],
          ),
        ],
      ),
    );
  }
}

class _ThemeChip extends StatelessWidget {
  const _ThemeChip({
    required this.label,
    required this.enabled,
  });

  final String label;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: enabled
            ? AppColors.primary.withValues(alpha: 0.18)
            : AppColors.surfaceElevated.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        border: Border.all(
          color: enabled ? AppColors.primaryLight : AppColors.cardBorder,
        ),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: AppTextStyles.labelLarge.copyWith(
              color: enabled ? AppColors.primaryLight : AppColors.textMuted,
            ),
          ),
          if (!enabled) ...[
            const SizedBox(height: 6),
            const _ComingSoonChip(label: 'Coming Soon'),
          ],
        ],
      ),
    );
  }
}

class _SubscriptionCard extends StatelessWidget {
  const _SubscriptionCard({required this.user});

  final UserModel user;

  @override
  Widget build(BuildContext context) {
    final usedGb = user.dataUsed / (1024 * 1024 * 1024);
    final limitGb = user.dataLimit / (1024 * 1024 * 1024);
    final progress = user.dataLimit == 0 ? 0.0 : user.dataUsed / user.dataLimit;
    final isFree = user.plan == UserPlan.free;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(AppDimensions.radiusXl),
          border: Border.all(color: AppColors.cardBorder),
          boxShadow: AppDimensions.shadowMd,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_planName(user.plan)} Plan',
                        style: AppTextStyles.headlineMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user.expiryDate == null
                            ? 'Renews when upgraded'
                            : 'Expires ${user.expiryDate!.month}/${user.expiryDate!.day}/${user.expiryDate!.year}',
                        style: AppTextStyles.bodySmall,
                      ),
                    ],
                  ),
                ),
                if (isFree) const _ComingSoonChip(label: 'Free'),
              ],
            ),
            const SizedBox(height: 18),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
              child: LinearProgressIndicator(
                value: progress.clamp(0, 1),
                minHeight: 8,
                color: AppColors.primaryLight,
                backgroundColor: AppColors.background,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${usedGb.toStringAsFixed(1)} GB / ${limitGb.toStringAsFixed(0)} GB used',
              style: AppTextStyles.monoSmall,
            ),
            if (isFree) ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primary, AppColors.primaryLight],
                    ),
                    borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                  ),
                  child: ElevatedButton(
                    onPressed: () => context.push(AppRoutes.subscription),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.transparent,
                      shadowColor: AppColors.transparent,
                    ),
                    child: const Text('Upgrade'),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ComingSoonChip extends StatelessWidget {
  const _ComingSoonChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.36)),
      ),
      child: Text(
        label,
        style: AppTextStyles.bodySmall.copyWith(
          color: AppColors.warning,
          fontSize: 10,
        ),
      ),
    );
  }
}

String _protocolDescription(VpnProtocol protocol) {
  return switch (protocol) {
    VpnProtocol.openVpn => 'Reliable compatibility for restrictive networks.',
    VpnProtocol.wireGuard =>
      'Fastest modern protocol with excellent battery use.',
    VpnProtocol.ikev2 => 'Stable reconnection when switching networks.',
    VpnProtocol.sstp => 'Fallback protocol for strict firewalls.',
  };
}

String _planName(UserPlan plan) {
  return switch (plan) {
    UserPlan.free => 'Free',
    UserPlan.pro => 'Pro',
    UserPlan.enterprise => 'Enterprise',
  };
}
