import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/server_model.dart';
import '../../../data/models/vpn_status_model.dart';
import '../../../data/repositories/vpn_repository.dart';

part 'vpn_event.dart';
part 'vpn_state.dart';

/// Coordinates VPN service operations and exposes connection state to the UI.
class VpnBloc extends Bloc<VpnEvent, VpnState> {
  /// Creates a VPN bloc backed by [VpnRepository].
  VpnBloc(this._vpnRepository) : super(const VpnInitial()) {
    on<ConnectVpn>(_onConnectVpn);
    on<DisconnectVpn>(_onDisconnectVpn);
    on<RefreshStatus>(_onRefreshStatus);
    on<SessionTick>(_onSessionTick);
    on<_VpnStatusChanged>(_onVpnStatusChanged);
    on<_VpnStatusFailed>(_onVpnStatusFailed);

    add(const RefreshStatus());
  }

  final VpnRepository _vpnRepository;
  StreamSubscription<VpnStatusModel>? _statusSubscription;
  Timer? _sessionTimer;

  Future<void> _onConnectVpn(
    ConnectVpn event,
    Emitter<VpnState> emit,
  ) async {
    emit(VpnConnecting.withServer(event.server));

    try {
      await _vpnRepository.connect(event.server);
      final connectionTime = DateTime.now();
      emit(
        VpnConnected(
          status: VpnStatusModel(
            state: VpnConnectionState.connected,
            connectedServer: event.server,
            currentIp: event.server.ipAddress,
            connectionTime: connectionTime,
          ),
        ),
      );
      _startSessionTimer();
    } catch (error, stackTrace) {
      _stopSessionTimer();
      addError(error, stackTrace);
      emit(VpnError(message: _errorMessage(error)));
    }
  }

  Future<void> _onDisconnectVpn(
    DisconnectVpn event,
    Emitter<VpnState> emit,
  ) async {
    final previousStatus = state.status;
    emit(VpnDisconnecting(status: previousStatus));

    try {
      await _vpnRepository.disconnect();
      _stopSessionTimer();
      emit(const VpnDisconnected());
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(VpnError(message: _errorMessage(error), status: previousStatus));
    }
  }

  Future<void> _onRefreshStatus(
    RefreshStatus event,
    Emitter<VpnState> emit,
  ) async {
    await _statusSubscription?.cancel();

    try {
      _statusSubscription = _vpnRepository.watchStatus().listen(
        (status) => add(_VpnStatusChanged(status)),
        onError: (Object error, StackTrace stackTrace) {
          add(_VpnStatusFailed(error, stackTrace));
        },
      );
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(VpnError(message: _errorMessage(error), status: state.status));
    }
  }

  void _onSessionTick(SessionTick event, Emitter<VpnState> emit) {
    final currentState = state;
    if (currentState is! VpnConnected) {
      _stopSessionTimer();
      return;
    }

    final connectionTime = currentState.status.connectionTime ?? DateTime.now();
    final duration = DateTime.now().difference(connectionTime);

    emit(
      currentState.copyWith(
        status: currentState.status.copyWith(
          sessionDuration: duration,
          bytesDownloaded: _downloadedBytes(duration, currentState.status),
          bytesUploaded: _uploadedBytes(duration, currentState.status),
        ),
      ),
    );
  }

  void _onVpnStatusChanged(
    _VpnStatusChanged event,
    Emitter<VpnState> emit,
  ) {
    switch (event.status.state) {
      case VpnConnectionState.connected:
        emit(VpnConnected(status: event.status));
        _startSessionTimer();
      case VpnConnectionState.connecting:
        emit(VpnConnecting.withServer(event.status.connectedServer));
      case VpnConnectionState.disconnecting:
        emit(VpnDisconnecting(status: event.status));
      case VpnConnectionState.disconnected:
        _stopSessionTimer();
        emit(VpnDisconnected(status: event.status));
      case VpnConnectionState.error:
        _stopSessionTimer();
        emit(
          VpnError(
            message: 'VPN connection error',
            status: event.status,
          ),
        );
    }
  }

  void _onVpnStatusFailed(
    _VpnStatusFailed event,
    Emitter<VpnState> emit,
  ) {
    addError(event.error, event.stackTrace);
    _stopSessionTimer();
    emit(VpnError(message: _errorMessage(event.error), status: state.status));
  }

  void _startSessionTimer() {
    _sessionTimer?.cancel();
    _sessionTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => add(const SessionTick()),
    );
  }

  void _stopSessionTimer() {
    _sessionTimer?.cancel();
    _sessionTimer = null;
  }

  String _errorMessage(Object error) {
    if (error is TimeoutException) {
      return 'The VPN request timed out. Please try again.';
    }

    return error.toString().replaceFirst('Exception: ', '');
  }

  int _downloadedBytes(Duration duration, VpnStatusModel status) {
    final server = status.connectedServer;
    final qualityFactor = server == null ? 1.0 : (115 - server.ping) / 100;
    final loadFactor = server == null ? 1.0 : (120 - server.serverLoad) / 100;
    final mbPerSecond = (5.2 * qualityFactor * loadFactor).clamp(1.2, 8.8);

    return (duration.inSeconds * mbPerSecond * 1024 * 1024).round();
  }

  int _uploadedBytes(Duration duration, VpnStatusModel status) {
    final server = status.connectedServer;
    final qualityFactor = server == null ? 1.0 : (110 - server.ping) / 100;
    final loadFactor = server == null ? 1.0 : (115 - server.serverLoad) / 100;
    final mbPerSecond = (1.9 * qualityFactor * loadFactor).clamp(0.6, 4.1);

    return (duration.inSeconds * mbPerSecond * 1024 * 1024).round();
  }

  @override
  Future<void> close() async {
    _stopSessionTimer();
    await _statusSubscription?.cancel();
    return super.close();
  }
}
