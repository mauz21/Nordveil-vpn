import 'dart:async';
import 'dart:math';

import 'package:rxdart/rxdart.dart';

import '../models/server_model.dart';
import '../models/vpn_status_model.dart';
import 'vpn_exception.dart';

/// Platform-agnostic contract for VPN connection control and status updates.
abstract interface class VpnService {
  /// Emits the latest VPN status whenever the tunnel state changes.
  Stream<VpnStatusModel> get statusStream;

  /// Starts a VPN connection to [server].
  Future<void> connect(ServerModel server);

  /// Disconnects the active VPN tunnel.
  Future<void> disconnect();

  /// Reads the current VPN status snapshot.
  Future<VpnStatusModel> getStatus();

  /// Resolves the current public IP address known by the VPN layer.
  Future<String> getCurrentIp();
}

/// Development VPN implementation that simulates realistic tunnel behavior.
class MockVpnService implements VpnService {
  /// Creates a mock VPN service seeded with a disconnected status.
  MockVpnService()
      : _statusSubject = BehaviorSubject<VpnStatusModel>.seeded(
          const VpnStatusModel(state: VpnConnectionState.disconnected),
        );

  final BehaviorSubject<VpnStatusModel> _statusSubject;
  final Random _random = Random();
  Timer? _trafficTimer;
  DateTime? _connectionStartedAt;
  ServerModel? _connectedServer;

  @override
  Stream<VpnStatusModel> get statusStream => _statusSubject.stream;

  /// Simulates a delayed connect flow and starts traffic counters.
  @override
  Future<void> connect(ServerModel server) async {
    try {
      _trafficTimer?.cancel();
      _connectedServer = server;

      await Future<void>.delayed(const Duration(milliseconds: 500));
      _emit(
        VpnStatusModel(
          state: VpnConnectionState.connecting,
          connectedServer: server,
          currentIp: await getCurrentIp(),
        ),
      );

      await Future<void>.delayed(const Duration(milliseconds: 2500));
      _connectionStartedAt = DateTime.now();
      _emit(
        VpnStatusModel(
          state: VpnConnectionState.connected,
          connectedServer: server,
          currentIp: server.ipAddress,
          connectionTime: _connectionStartedAt,
        ),
      );
      _startTrafficSimulation(server);
    } catch (error, stackTrace) {
      _emitError('Unable to connect to VPN.', error, stackTrace);
      throw VpnConnectionException(
        'Unable to connect to ${server.countryName}.',
        cause: error,
      );
    }
  }

  /// Simulates a delayed disconnect flow and resets traffic state.
  @override
  Future<void> disconnect() async {
    try {
      final previous = _statusSubject.value;

      await Future<void>.delayed(const Duration(milliseconds: 300));
      _emit(previous.copyWith(state: VpnConnectionState.disconnecting));

      await Future<void>.delayed(const Duration(milliseconds: 800));
      _trafficTimer?.cancel();
      _trafficTimer = null;
      _connectionStartedAt = null;
      _connectedServer = null;
      _emit(
        const VpnStatusModel(
          state: VpnConnectionState.disconnected,
          currentIp: '103.88.72.104',
        ),
      );
    } catch (error, stackTrace) {
      _emitError('Unable to disconnect from VPN.', error, stackTrace);
      throw VpnConnectionException(
        'Unable to disconnect from VPN.',
        cause: error,
      );
    }
  }

  /// Returns the latest mock VPN status.
  @override
  Future<VpnStatusModel> getStatus() async {
    if (_statusSubject.isClosed) {
      throw const VpnConnectionException('VPN status stream is closed.');
    }

    return _statusSubject.value;
  }

  /// Returns the connected server IP or a simulated ISP IP.
  @override
  Future<String> getCurrentIp() async {
    final status = _statusSubject.value;
    if (status.state == VpnConnectionState.connected &&
        status.connectedServer != null) {
      return status.connectedServer!.ipAddress;
    }

    return '103.88.72.${100 + _random.nextInt(80)}';
  }

  /// Releases timers and closes the status stream.
  Future<void> dispose() async {
    _trafficTimer?.cancel();
    await _statusSubject.close();
  }

  void _startTrafficSimulation(ServerModel server) {
    _trafficTimer?.cancel();
    _trafficTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      final current = _statusSubject.value;
      if (current.state != VpnConnectionState.connected ||
          _connectionStartedAt == null) {
        return;
      }

      final ping = _simulatedPing(server);
      final downloadIncrement =
          ((4.2 + (80 - ping) / 18) * 1024 * 1024).round();
      final uploadIncrement = ((1.1 + (80 - ping) / 42) * 1024 * 1024).round();

      _emit(
        current.copyWith(
          sessionDuration: DateTime.now().difference(_connectionStartedAt!),
          bytesDownloaded: current.bytesDownloaded + downloadIncrement,
          bytesUploaded: current.bytesUploaded + uploadIncrement,
          connectedServer: server.copyWith(ping: ping),
          currentIp: server.ipAddress,
        ),
      );
    });
  }

  int _simulatedPing(ServerModel server) {
    final variance = _random.nextInt(17) - 8;
    return (server.ping + variance).clamp(20, 80);
  }

  void _emit(VpnStatusModel status) {
    if (!_statusSubject.isClosed) {
      _statusSubject.add(status);
    }
  }

  void _emitError(String message, Object error, StackTrace stackTrace) {
    _emit(
      VpnStatusModel(
        state: VpnConnectionState.error,
        connectedServer: _connectedServer,
        currentIp: _statusSubject.value.currentIp,
      ),
    );
    if (!_statusSubject.isClosed) {
      _statusSubject.addError(
        VpnConnectionException(message, cause: error),
        stackTrace,
      );
    }
  }
}
