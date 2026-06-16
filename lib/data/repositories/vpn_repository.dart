import '../models/server_model.dart';
import '../models/vpn_status_model.dart';
import '../services/vpn_service.dart';

/// Repository wrapper that exposes VPN service operations to BLoCs.
class VpnRepository {
  /// Creates a repository backed by [VpnService].
  const VpnRepository(this._vpnService);

  final VpnService _vpnService;

  /// Watches VPN status updates.
  Stream<VpnStatusModel> watchStatus() {
    return _vpnService.statusStream;
  }

  /// Connects to the supplied VPN server.
  Future<void> connect(ServerModel server) {
    return _vpnService.connect(server);
  }

  /// Disconnects the current VPN session.
  Future<void> disconnect() {
    return _vpnService.disconnect();
  }

  /// Reads the latest VPN status.
  Future<VpnStatusModel> getStatus() {
    return _vpnService.getStatus();
  }

  /// Reads the current public IP address.
  Future<String> getCurrentIp() {
    return _vpnService.getCurrentIp();
  }
}
