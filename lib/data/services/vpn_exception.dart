/// Base exception type for VPN domain failures.
class VpnException implements Exception {
  /// Creates a VPN exception with a stable [code] and optional [cause].
  const VpnException(
    this.message, {
    this.code = 'vpn_error',
    this.cause,
  });

  final String message;
  final String code;
  final Object? cause;

  @override
  String toString() => 'VpnException($code): $message';
}

/// Exception thrown when connect or disconnect operations fail.
class VpnConnectionException extends VpnException {
  /// Creates a connection-specific VPN exception.
  const VpnConnectionException(
    super.message, {
    super.code = 'vpn_connection_error',
    super.cause,
  });
}

/// Exception thrown when native platform channel calls fail.
class VpnPlatformException extends VpnException {
  /// Creates a platform-specific VPN exception.
  const VpnPlatformException(
    super.message, {
    super.code = 'vpn_platform_error',
    super.cause,
  });
}

/// Exception thrown when secure storage operations fail.
class VpnStorageException extends VpnException {
  /// Creates a storage-specific VPN exception.
  const VpnStorageException(
    super.message, {
    super.code = 'vpn_storage_error',
    super.cause,
  });
}
