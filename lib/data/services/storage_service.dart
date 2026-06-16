import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../presentation/blocs/settings/settings_bloc.dart';
import '../models/server_model.dart';
import 'vpn_exception.dart';

/// Secure persistence facade for credentials, server selection, and settings.
class StorageService {
  /// Creates secure storage backed by [FlutterSecureStorage].
  StorageService({
    FlutterSecureStorage secureStorage = const FlutterSecureStorage(),
  }) : _secureStorage = secureStorage;

  static const _usernameKey = 'credentials.username';
  static const _passwordKey = 'credentials.password';
  static const _selectedServerKey = 'vpn.selected_server';
  static const _settingsKey = 'settings.state';

  final FlutterSecureStorage _secureStorage;

  /// Stores username and password in encrypted platform storage.
  Future<void> saveCredentials(String username, String password) async {
    try {
      await Future.wait([
        _secureStorage.write(key: _usernameKey, value: username),
        _secureStorage.write(key: _passwordKey, value: password),
      ]);
    } catch (error) {
      throw VpnStorageException(
        'Unable to save credentials securely.',
        cause: error,
      );
    }
  }

  /// Reads saved credentials or returns null if none exist.
  Future<Map<String, String>?> getCredentials() async {
    try {
      final username = await _secureStorage.read(key: _usernameKey);
      final password = await _secureStorage.read(key: _passwordKey);

      if (username == null || password == null) {
        return null;
      }

      return {'username': username, 'password': password};
    } catch (error) {
      throw VpnStorageException(
        'Unable to read credentials.',
        cause: error,
      );
    }
  }

  /// Persists the user's selected server.
  Future<void> saveSelectedServer(ServerModel server) async {
    try {
      await _secureStorage.write(
        key: _selectedServerKey,
        value: jsonEncode(server.toJson()),
      );
    } catch (error) {
      throw VpnStorageException(
        'Unable to save selected server.',
        cause: error,
      );
    }
  }

  /// Reads the saved selected server or returns null.
  Future<ServerModel?> getSelectedServer() async {
    try {
      final value = await _secureStorage.read(key: _selectedServerKey);
      if (value == null) {
        return null;
      }

      return ServerModel.fromJson(jsonDecode(value) as Map<String, dynamic>);
    } catch (error) {
      throw VpnStorageException(
        'Unable to read selected server.',
        cause: error,
      );
    }
  }

  /// Persists user-facing VPN settings.
  Future<void> saveSettings(SettingsState settings) async {
    try {
      await _secureStorage.write(
        key: _settingsKey,
        value: jsonEncode(_settingsToJson(settings)),
      );
    } catch (error) {
      throw VpnStorageException(
        'Unable to save settings.',
        cause: error,
      );
    }
  }

  /// Reads persisted settings or returns defaults.
  Future<SettingsState> getSettings() async {
    try {
      final value = await _secureStorage.read(key: _settingsKey);
      if (value == null) {
        return const SettingsState();
      }

      return _settingsFromJson(jsonDecode(value) as Map<String, dynamic>);
    } catch (error) {
      throw VpnStorageException(
        'Unable to read settings.',
        cause: error,
      );
    }
  }

  /// Clears all secure storage owned by the app.
  Future<void> clearAll() async {
    try {
      await _secureStorage.deleteAll();
    } catch (error) {
      throw VpnStorageException(
        'Unable to clear secure storage.',
        cause: error,
      );
    }
  }

  Map<String, dynamic> _settingsToJson(SettingsState settings) {
    return {
      'killSwitchEnabled': settings.killSwitchEnabled,
      'autoConnectEnabled': settings.autoConnectEnabled,
      'dnsLeakProtectionEnabled': settings.dnsLeakProtectionEnabled,
      'customDnsEnabled': settings.customDnsEnabled,
      'customDnsServer': settings.customDnsServer,
      'ipv6LeakProtectionEnabled': settings.ipv6LeakProtectionEnabled,
      'selectedProtocol': settings.selectedProtocol.label,
    };
  }

  SettingsState _settingsFromJson(Map<String, dynamic> json) {
    return SettingsState(
      killSwitchEnabled: json['killSwitchEnabled'] as bool? ?? true,
      autoConnectEnabled: json['autoConnectEnabled'] as bool? ?? false,
      dnsLeakProtectionEnabled:
          json['dnsLeakProtectionEnabled'] as bool? ?? true,
      customDnsEnabled: json['customDnsEnabled'] as bool? ?? false,
      customDnsServer: json['customDnsServer'] as String? ?? '1.1.1.1',
      ipv6LeakProtectionEnabled:
          json['ipv6LeakProtectionEnabled'] as bool? ?? true,
      selectedProtocol:
          VpnProtocol.fromJson(json['selectedProtocol'] as String?),
    );
  }
}
