part of 'vpn_bloc.dart';

/// Base state carrying the latest VPN status and optional message.
sealed class VpnState extends Equatable {
  /// Creates a VPN state.
  const VpnState({
    required this.status,
    this.message,
  });

  final VpnStatusModel status;
  final String? message;

  @override
  List<Object?> get props => [status, message];
}

/// Initial VPN state before the service status has been refreshed.
final class VpnInitial extends VpnState {
  /// Creates the initial disconnected state.
  const VpnInitial()
      : super(
          status: const VpnStatusModel(
            state: VpnConnectionState.disconnected,
          ),
        );
}

/// State emitted while a connection attempt is in progress.
final class VpnConnecting extends VpnState {
  /// Creates a connecting state.
  const VpnConnecting({required super.status});

  /// Creates a connecting state for an optional target server.
  factory VpnConnecting.withServer(ServerModel? server) {
    return VpnConnecting(
      status: VpnStatusModel(
        state: VpnConnectionState.connecting,
        connectedServer: server,
      ),
    );
  }
}

/// State emitted when the tunnel is active.
final class VpnConnected extends VpnState {
  /// Creates a connected state.
  const VpnConnected({required super.status});

  /// Returns a copy with an updated status snapshot.
  VpnConnected copyWith({VpnStatusModel? status}) {
    return VpnConnected(status: status ?? this.status);
  }
}

/// State emitted while the tunnel is disconnecting.
final class VpnDisconnecting extends VpnState {
  /// Creates a disconnecting state.
  const VpnDisconnecting({required super.status});
}

/// State emitted once no VPN tunnel is active.
final class VpnDisconnected extends VpnState {
  /// Creates a disconnected state.
  const VpnDisconnected({
    super.status = const VpnStatusModel(
      state: VpnConnectionState.disconnected,
    ),
  });
}

/// State emitted when a VPN operation fails.
final class VpnError extends VpnState {
  /// Creates an error state with a user-facing [message].
  const VpnError({
    required String message,
    VpnStatusModel? status,
  }) : super(
          status:
              status ?? const VpnStatusModel(state: VpnConnectionState.error),
          message: message,
        );
}
