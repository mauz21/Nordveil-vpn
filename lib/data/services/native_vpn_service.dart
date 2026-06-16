import 'package:flutter/services.dart';

import '../models/server_model.dart';
import '../models/vpn_status_model.dart';
import 'vpn_exception.dart';
import 'vpn_service.dart';

/// MethodChannel-backed VPN implementation used by release builds.
class NativeVpnService implements VpnService {
  /// Creates a native VPN service with an injectable channel for tests.
  NativeVpnService({MethodChannel? channel})
      : _channel = channel ?? const MethodChannel(_channelName);

  static const String _channelName = 'com.nordveil.app/vpn';

  final MethodChannel _channel;

  VpnStatusModel _lastStatus =
      const VpnStatusModel(state: VpnConnectionState.disconnected);

  /// Emits a status snapshot read from the native VPN engine.
  @override
  Stream<VpnStatusModel> get statusStream async* {
    yield await getStatus();
  }

  /// Sends a connect request and server config over the VPN MethodChannel.
  @override
  Future<void> connect(ServerModel server) async {
    try {
      _lastStatus = VpnStatusModel(
        state: VpnConnectionState.connecting,
        connectedServer: server,
      );
      await _channel.invokeMethod<void>('connect', _configForServer(server));
      _lastStatus = VpnStatusModel(
        state: VpnConnectionState.connected,
        connectedServer: server,
        currentIp: server.ipAddress,
        connectionTime: DateTime.now(),
      );
    } on PlatformException catch (error) {
      _lastStatus = _errorStatus(server);
      throw VpnPlatformException(
        error.message ?? 'Native VPN connect failed.',
        code: error.code,
        cause: error,
      );
    } catch (error) {
      _lastStatus = _errorStatus(server);
      throw VpnPlatformException(
        'Native VPN connect failed.',
        cause: error,
      );
    }
  }

  /// Sends a disconnect request over the VPN MethodChannel.
  @override
  Future<void> disconnect() async {
    try {
      _lastStatus =
          _lastStatus.copyWith(state: VpnConnectionState.disconnecting);
      await _channel.invokeMethod<void>('disconnect');
      _lastStatus =
          const VpnStatusModel(state: VpnConnectionState.disconnected);
    } on PlatformException catch (error) {
      _lastStatus = _errorStatus(_lastStatus.connectedServer);
      throw VpnPlatformException(
        error.message ?? 'Native VPN disconnect failed.',
        code: error.code,
        cause: error,
      );
    } catch (error) {
      _lastStatus = _errorStatus(_lastStatus.connectedServer);
      throw VpnPlatformException(
        'Native VPN disconnect failed.',
        cause: error,
      );
    }
  }

  /// Reads the current tunnel status from the native VPN engine.
  @override
  Future<VpnStatusModel> getStatus() async {
    try {
      final response = await _channel.invokeMapMethod<String, dynamic>(
        'getStatus',
      );
      if (response == null) {
        return _lastStatus;
      }

      _lastStatus = VpnStatusModel.fromJson(response);
      return _lastStatus;
    } on PlatformException catch (error) {
      _lastStatus = _errorStatus(_lastStatus.connectedServer);
      return _lastStatus.copyWith(currentIp: error.message ?? '');
    } catch (_) {
      _lastStatus = _errorStatus(_lastStatus.connectedServer);
      return _lastStatus;
    }
  }

  /// Returns the public IP reported by the native VPN status.
  @override
  Future<String> getCurrentIp() async {
    final status = await getStatus();
    return status.currentIp;
  }

  Map<String, dynamic> _configForServer(ServerModel server) {
    return {
      'id': server.id,
      'host': server.ipAddress,
      'countryCode': server.countryCode,
      'protocol': server.protocol.label,
      'serverGroup': server.serverGroup,
    };
  }

  VpnStatusModel _errorStatus(ServerModel? server) {
    return VpnStatusModel(
      state: VpnConnectionState.error,
      connectedServer: server,
      currentIp: _lastStatus.currentIp,
      connectionTime: _lastStatus.connectionTime,
    );
  }
}
