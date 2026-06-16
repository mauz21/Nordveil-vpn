part of 'vpn_bloc.dart';

/// Base event for VPN connection workflows.
sealed class VpnEvent extends Equatable {
  /// Creates a VPN event.
  const VpnEvent();

  @override
  List<Object?> get props => [];
}

/// Requests a VPN connection to a specific server.
final class ConnectVpn extends VpnEvent {
  /// Creates a connect request for [server].
  const ConnectVpn(this.server);

  final ServerModel server;

  @override
  List<Object?> get props => [server];
}

/// Requests disconnection from the active VPN tunnel.
final class DisconnectVpn extends VpnEvent {
  /// Creates a disconnect request.
  const DisconnectVpn();
}

/// Requests an immediate VPN status refresh.
final class RefreshStatus extends VpnEvent {
  /// Creates a status refresh request.
  const RefreshStatus();
}

/// Advances connected-session timing and counters.
final class SessionTick extends VpnEvent {
  /// Creates a session timer tick.
  const SessionTick();
}

final class _VpnStatusChanged extends VpnEvent {
  const _VpnStatusChanged(this.status);

  final VpnStatusModel status;

  @override
  List<Object?> get props => [status];
}

final class _VpnStatusFailed extends VpnEvent {
  const _VpnStatusFailed(this.error, this.stackTrace);

  final Object error;
  final StackTrace stackTrace;

  @override
  List<Object?> get props => [error, stackTrace];
}
