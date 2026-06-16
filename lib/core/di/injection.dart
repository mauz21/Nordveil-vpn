import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';

import '../../data/repositories/server_repository.dart';
import '../../data/repositories/vpn_repository.dart';
import '../../data/services/native_vpn_service.dart';
import '../../data/services/storage_service.dart';
import '../../data/services/vpn_service.dart';
import '../../presentation/blocs/server/server_bloc.dart';
import '../../presentation/blocs/settings/settings_bloc.dart';
import '../../presentation/blocs/vpn/vpn_bloc.dart';

/// Global service locator used by the app bootstrap.
final GetIt getIt = GetIt.instance;

/// Registers repositories, services, and BLoC factories.
Future<void> configureDependencies() async {
  if (getIt.isRegistered<VpnService>()) {
    return;
  }

  getIt
    ..registerLazySingleton<StorageService>(StorageService.new)
    ..registerLazySingleton<ServerRepository>(
      () => const RemoteServerRepository(),
    )
    ..registerLazySingleton<VpnService>(
      () => kReleaseMode ? NativeVpnService() : MockVpnService(),
      dispose: (service) async {
        if (service is MockVpnService) {
          await service.dispose();
        }
      },
    )
    ..registerLazySingleton<VpnRepository>(
      () => VpnRepository(getIt<VpnService>()),
    )
    ..registerFactory(() => ServerBloc(getIt<ServerRepository>()))
    ..registerFactory(() => VpnBloc(getIt<VpnRepository>()))
    ..registerFactory(SettingsBloc.new);
}
