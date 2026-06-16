import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/server_model.dart';

part 'settings_event.dart';
part 'settings_state.dart';

/// Manages user-facing VPN settings.
class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  /// Creates a settings bloc with default NordVeil settings.
  SettingsBloc() : super(const SettingsState()) {
    on<ToggleKillSwitch>(_onToggleKillSwitch);
    on<ToggleAutoConnect>(_onToggleAutoConnect);
    on<ChangeProtocol>(_onChangeProtocol);
    on<ToggleDnsLeak>(_onToggleDnsLeak);
    on<ToggleCustomDns>(_onToggleCustomDns);
    on<UpdateCustomDns>(_onUpdateCustomDns);
    on<ToggleIpv6LeakProtection>(_onToggleIpv6LeakProtection);
  }

  void _onToggleKillSwitch(
    ToggleKillSwitch event,
    Emitter<SettingsState> emit,
  ) {
    emit(state.copyWith(killSwitchEnabled: !state.killSwitchEnabled));
  }

  void _onToggleAutoConnect(
    ToggleAutoConnect event,
    Emitter<SettingsState> emit,
  ) {
    emit(state.copyWith(autoConnectEnabled: !state.autoConnectEnabled));
  }

  void _onChangeProtocol(
    ChangeProtocol event,
    Emitter<SettingsState> emit,
  ) {
    emit(state.copyWith(selectedProtocol: event.protocol));
  }

  void _onToggleDnsLeak(
    ToggleDnsLeak event,
    Emitter<SettingsState> emit,
  ) {
    emit(
      state.copyWith(
        dnsLeakProtectionEnabled: !state.dnsLeakProtectionEnabled,
      ),
    );
  }

  void _onToggleCustomDns(
    ToggleCustomDns event,
    Emitter<SettingsState> emit,
  ) {
    emit(state.copyWith(customDnsEnabled: !state.customDnsEnabled));
  }

  void _onUpdateCustomDns(
    UpdateCustomDns event,
    Emitter<SettingsState> emit,
  ) {
    emit(state.copyWith(customDnsServer: event.serverIp));
  }

  void _onToggleIpv6LeakProtection(
    ToggleIpv6LeakProtection event,
    Emitter<SettingsState> emit,
  ) {
    emit(
      state.copyWith(
        ipv6LeakProtectionEnabled: !state.ipv6LeakProtectionEnabled,
      ),
    );
  }
}
