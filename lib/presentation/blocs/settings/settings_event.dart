part of 'settings_bloc.dart';

/// Base event for changing VPN settings.
sealed class SettingsEvent extends Equatable {
  /// Creates a settings event.
  const SettingsEvent();

  @override
  List<Object?> get props => [];
}

/// Toggles kill switch protection.
final class ToggleKillSwitch extends SettingsEvent {
  /// Creates a kill switch toggle request.
  const ToggleKillSwitch();
}

/// Toggles auto-connect behavior.
final class ToggleAutoConnect extends SettingsEvent {
  /// Creates an auto-connect toggle request.
  const ToggleAutoConnect();
}

/// Changes the preferred VPN protocol.
final class ChangeProtocol extends SettingsEvent {
  /// Creates a protocol change request.
  const ChangeProtocol(this.protocol);

  final VpnProtocol protocol;

  @override
  List<Object?> get props => [protocol];
}

/// Toggles DNS leak protection.
final class ToggleDnsLeak extends SettingsEvent {
  /// Creates a DNS leak toggle request.
  const ToggleDnsLeak();
}

/// Toggles custom DNS usage.
final class ToggleCustomDns extends SettingsEvent {
  /// Creates a custom DNS toggle request.
  const ToggleCustomDns();
}

/// Updates the custom DNS server IP.
final class UpdateCustomDns extends SettingsEvent {
  /// Creates a custom DNS update request.
  const UpdateCustomDns(this.serverIp);

  final String serverIp;

  @override
  List<Object?> get props => [serverIp];
}

/// Toggles IPv6 leak protection.
final class ToggleIpv6LeakProtection extends SettingsEvent {
  /// Creates an IPv6 leak protection toggle request.
  const ToggleIpv6LeakProtection();
}
