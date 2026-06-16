import '../models/server_model.dart';

/// Contract for loading VPN server locations.
abstract interface class ServerRepository {
  /// Fetches available servers from the backing data source.
  Future<List<ServerModel>> fetchServers();
}

/// Mock remote server repository used until the production API is connected.
class RemoteServerRepository implements ServerRepository {
  /// Creates the mock server repository.
  const RemoteServerRepository();

  /// Returns a realistic fixed server catalog.
  @override
  Future<List<ServerModel>> fetchServers() async {
    return const [
      ServerModel(
        id: 'us-nyc-01',
        countryName: 'United States',
        countryCode: 'US',
        cityName: 'New York',
        flagEmoji: '🇺🇸',
        serverLoad: 42,
        ping: 36,
        isPremium: false,
        isRecommended: true,
        protocol: VpnProtocol.wireGuard,
        ipAddress: '104.21.44.12',
        serverGroup: 'americas',
      ),
      ServerModel(
        id: 'uk-lon-02',
        countryName: 'United Kingdom',
        countryCode: 'GB',
        cityName: 'London',
        flagEmoji: '🇬🇧',
        serverLoad: 28,
        ping: 44,
        isPremium: false,
        isRecommended: true,
        protocol: VpnProtocol.wireGuard,
        ipAddress: '185.199.109.24',
        serverGroup: 'europe',
      ),
      ServerModel(
        id: 'de-fra-01',
        countryName: 'Germany',
        countryCode: 'DE',
        cityName: 'Frankfurt',
        flagEmoji: '🇩🇪',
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
        flagEmoji: '🇸🇬',
        serverLoad: 63,
        ping: 86,
        isPremium: true,
        isRecommended: false,
        protocol: VpnProtocol.ikev2,
        ipAddress: '172.67.211.81',
        serverGroup: 'asia-pacific',
      ),
      ServerModel(
        id: 'ca-tor-01',
        countryName: 'Canada',
        countryCode: 'CA',
        cityName: 'Toronto',
        flagEmoji: '🇨🇦',
        serverLoad: 51,
        ping: 62,
        isPremium: false,
        isRecommended: false,
        protocol: VpnProtocol.openVpn,
        ipAddress: '141.101.114.42',
        serverGroup: 'americas',
      ),
    ];
  }
}
