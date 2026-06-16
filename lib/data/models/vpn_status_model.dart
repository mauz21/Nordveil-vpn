import 'package:equatable/equatable.dart';

import 'server_model.dart';

/// Connection lifecycle states emitted by the VPN layer.
enum VpnConnectionState {
  disconnected,
  connecting,
  connected,
  disconnecting,
  error,
}

/// Snapshot of the current VPN session and transfer counters.
class VpnStatusModel extends Equatable {
  /// Creates a VPN status snapshot.
  const VpnStatusModel({
    required this.state,
    this.connectedServer,
    this.sessionDuration = Duration.zero,
    this.bytesDownloaded = 0,
    this.bytesUploaded = 0,
    this.currentIp = '',
    this.connectionTime,
  });

  final VpnConnectionState state;
  final ServerModel? connectedServer;
  final Duration sessionDuration;
  final int bytesDownloaded;
  final int bytesUploaded;
  final String currentIp;
  final DateTime? connectionTime;

  /// Whether the tunnel is currently connected.
  bool get isConnected => state == VpnConnectionState.connected;

  /// Session duration formatted as mm:ss or hh:mm:ss.
  String get formattedDuration {
    final hours = sessionDuration.inHours;
    final minutes = sessionDuration.inMinutes.remainder(60);
    final seconds = sessionDuration.inSeconds.remainder(60);

    if (hours > 0) {
      return '${_twoDigits(hours)}:${_twoDigits(minutes)}:${_twoDigits(seconds)}';
    }

    return '${_twoDigits(minutes)}:${_twoDigits(seconds)}';
  }

  /// Downloaded bytes formatted with binary units.
  String get formattedDownloaded => formattedBytes(bytesDownloaded);

  /// Uploaded bytes formatted with binary units.
  String get formattedUploaded => formattedBytes(bytesUploaded);

  /// Formats a byte count into B, KB, MB, GB, or TB.
  static String formattedBytes(int bytes) {
    const units = ['B', 'KB', 'MB', 'GB', 'TB'];
    var value = bytes.toDouble();
    var unitIndex = 0;

    while (value >= 1024 && unitIndex < units.length - 1) {
      value /= 1024;
      unitIndex++;
    }

    if (unitIndex == 0) {
      return '${value.toStringAsFixed(0)} ${units[unitIndex]}';
    }

    return '${value.toStringAsFixed(value >= 10 ? 1 : 2)} ${units[unitIndex]}';
  }

  /// Returns a copy with selected fields replaced.
  VpnStatusModel copyWith({
    VpnConnectionState? state,
    ServerModel? connectedServer,
    Duration? sessionDuration,
    int? bytesDownloaded,
    int? bytesUploaded,
    String? currentIp,
    DateTime? connectionTime,
    bool clearServer = false,
    bool clearConnectionTime = false,
  }) {
    return VpnStatusModel(
      state: state ?? this.state,
      connectedServer:
          clearServer ? null : connectedServer ?? this.connectedServer,
      sessionDuration: sessionDuration ?? this.sessionDuration,
      bytesDownloaded: bytesDownloaded ?? this.bytesDownloaded,
      bytesUploaded: bytesUploaded ?? this.bytesUploaded,
      currentIp: currentIp ?? this.currentIp,
      connectionTime:
          clearConnectionTime ? null : connectionTime ?? this.connectionTime,
    );
  }

  /// Creates a status model from API, storage, or platform-channel JSON.
  factory VpnStatusModel.fromJson(Map<String, dynamic> json) {
    return VpnStatusModel(
      state: VpnConnectionState.values.firstWhere(
        (state) => state.name == json['state'],
        orElse: () => VpnConnectionState.disconnected,
      ),
      connectedServer: json['connectedServer'] == null
          ? null
          : ServerModel.fromJson(
              Map<String, dynamic>.from(json['connectedServer'] as Map),
            ),
      sessionDuration: Duration(
        seconds: (json['sessionDurationSeconds'] as num? ?? 0).toInt(),
      ),
      bytesDownloaded: (json['bytesDownloaded'] as num? ?? 0).toInt(),
      bytesUploaded: (json['bytesUploaded'] as num? ?? 0).toInt(),
      currentIp: json['currentIp'] as String? ?? '',
      connectionTime: json['connectionTime'] == null
          ? null
          : DateTime.parse(json['connectionTime'] as String),
    );
  }

  /// Serializes this status into storage or platform-channel JSON.
  Map<String, dynamic> toJson() {
    return {
      'state': state.name,
      'connectedServer': connectedServer?.toJson(),
      'sessionDurationSeconds': sessionDuration.inSeconds,
      'bytesDownloaded': bytesDownloaded,
      'bytesUploaded': bytesUploaded,
      'currentIp': currentIp,
      'connectionTime': connectionTime?.toIso8601String(),
    };
  }

  static String _twoDigits(int value) => value.toString().padLeft(2, '0');

  @override
  List<Object?> get props => [
        state,
        connectedServer,
        sessionDuration,
        bytesDownloaded,
        bytesUploaded,
        currentIp,
        connectionTime,
      ];
}
