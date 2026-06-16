import 'package:equatable/equatable.dart';

/// Supported VPN tunnel protocols exposed by NordVeil servers.
enum VpnProtocol {
  openVpn('OpenVPN'),
  wireGuard('WireGuard'),
  ikev2('IKEv2'),
  sstp('SSTP');

  const VpnProtocol(this.label);

  /// Human-readable protocol label used in the UI and native channel config.
  final String label;

  /// Parses a protocol label from JSON, defaulting to WireGuard.
  static VpnProtocol fromJson(String? value) {
    return VpnProtocol.values.firstWhere(
      (protocol) => protocol.label.toLowerCase() == value?.toLowerCase(),
      orElse: () => VpnProtocol.wireGuard,
    );
  }
}

/// Immutable VPN server record used by lists, connection state, and storage.
class ServerModel extends Equatable {
  /// Creates a server model with validated load and ping values.
  const ServerModel({
    required this.id,
    required this.countryName,
    required this.countryCode,
    required this.cityName,
    required this.flagEmoji,
    required this.serverLoad,
    required this.ping,
    required this.isPremium,
    required this.isRecommended,
    required this.protocol,
    required this.ipAddress,
    required this.serverGroup,
  })  : assert(serverLoad >= 0 && serverLoad <= 100),
        assert(ping >= 0);

  final String id;
  final String countryName;
  final String countryCode;
  final String cityName;
  final String flagEmoji;
  final int serverLoad;
  final int ping;
  final bool isPremium;
  final bool isRecommended;
  final VpnProtocol protocol;
  final String ipAddress;
  final String serverGroup;

  /// Returns a copy with selected fields replaced.
  ServerModel copyWith({
    String? id,
    String? countryName,
    String? countryCode,
    String? cityName,
    String? flagEmoji,
    int? serverLoad,
    int? ping,
    bool? isPremium,
    bool? isRecommended,
    VpnProtocol? protocol,
    String? ipAddress,
    String? serverGroup,
  }) {
    return ServerModel(
      id: id ?? this.id,
      countryName: countryName ?? this.countryName,
      countryCode: countryCode ?? this.countryCode,
      cityName: cityName ?? this.cityName,
      flagEmoji: flagEmoji ?? this.flagEmoji,
      serverLoad: (serverLoad ?? this.serverLoad).clamp(0, 100),
      ping: ping ?? this.ping,
      isPremium: isPremium ?? this.isPremium,
      isRecommended: isRecommended ?? this.isRecommended,
      protocol: protocol ?? this.protocol,
      ipAddress: ipAddress ?? this.ipAddress,
      serverGroup: serverGroup ?? this.serverGroup,
    );
  }

  /// Creates a [ServerModel] from API or persisted JSON.
  factory ServerModel.fromJson(Map<String, dynamic> json) {
    return ServerModel(
      id: json['id'] as String? ?? '',
      countryName: json['countryName'] as String? ?? '',
      countryCode: json['countryCode'] as String? ?? '',
      cityName: json['cityName'] as String? ?? '',
      flagEmoji: json['flagEmoji'] as String? ?? '',
      serverLoad: (json['serverLoad'] as num? ?? 0).toInt().clamp(0, 100),
      ping: (json['ping'] as num? ?? 0).toInt(),
      isPremium: json['isPremium'] as bool? ?? false,
      isRecommended: json['isRecommended'] as bool? ?? false,
      protocol: VpnProtocol.fromJson(json['protocol'] as String?),
      ipAddress: json['ipAddress'] as String? ?? '',
      serverGroup: json['serverGroup'] as String? ?? '',
    );
  }

  /// Serializes this server into API/storage friendly JSON.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'countryName': countryName,
      'countryCode': countryCode,
      'cityName': cityName,
      'flagEmoji': flagEmoji,
      'serverLoad': serverLoad,
      'ping': ping,
      'isPremium': isPremium,
      'isRecommended': isRecommended,
      'protocol': protocol.label,
      'ipAddress': ipAddress,
      'serverGroup': serverGroup,
    };
  }

  @override
  List<Object?> get props => [
        id,
        countryName,
        countryCode,
        cityName,
        flagEmoji,
        serverLoad,
        ping,
        isPremium,
        isRecommended,
        protocol,
        ipAddress,
        serverGroup,
      ];
}
