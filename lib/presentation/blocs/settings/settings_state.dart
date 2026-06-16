part of 'settings_bloc.dart';

/// Immutable state for all user-facing VPN settings.
class SettingsState extends Equatable {
  /// Creates settings with secure defaults.
  const SettingsState({
    this.killSwitchEnabled = true,
    this.autoConnectEnabled = false,
    this.dnsLeakProtectionEnabled = true,
    this.customDnsEnabled = false,
    this.customDnsServer = '1.1.1.1',
    this.ipv6LeakProtectionEnabled = true,
    this.selectedProtocol = VpnProtocol.wireGuard,
  });

  final bool killSwitchEnabled;
  final bool autoConnectEnabled;
  final bool dnsLeakProtectionEnabled;
  final bool customDnsEnabled;
  final String customDnsServer;
  final bool ipv6LeakProtectionEnabled;
  final VpnProtocol selectedProtocol;

  /// Returns a copy with selected settings replaced.
  SettingsState copyWith({
    bool? killSwitchEnabled,
    bool? autoConnectEnabled,
    bool? dnsLeakProtectionEnabled,
    bool? customDnsEnabled,
    String? customDnsServer,
    bool? ipv6LeakProtectionEnabled,
    VpnProtocol? selectedProtocol,
  }) {
    return SettingsState(
      killSwitchEnabled: killSwitchEnabled ?? this.killSwitchEnabled,
      autoConnectEnabled: autoConnectEnabled ?? this.autoConnectEnabled,
      dnsLeakProtectionEnabled:
          dnsLeakProtectionEnabled ?? this.dnsLeakProtectionEnabled,
      customDnsEnabled: customDnsEnabled ?? this.customDnsEnabled,
      customDnsServer: customDnsServer ?? this.customDnsServer,
      ipv6LeakProtectionEnabled:
          ipv6LeakProtectionEnabled ?? this.ipv6LeakProtectionEnabled,
      selectedProtocol: selectedProtocol ?? this.selectedProtocol,
    );
  }

  @override
  List<Object?> get props => [
        killSwitchEnabled,
        autoConnectEnabled,
        dnsLeakProtectionEnabled,
        customDnsEnabled,
        customDnsServer,
        ipv6LeakProtectionEnabled,
        selectedProtocol,
      ];
}
