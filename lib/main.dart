import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/di/injection.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/server_repository.dart';
import 'data/repositories/vpn_repository.dart';
import 'presentation/blocs/server/server_bloc.dart';
import 'presentation/blocs/settings/settings_bloc.dart';
import 'presentation/blocs/vpn/vpn_bloc.dart';

/// Boots dependency injection and launches NordVeil.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );
  await configureDependencies();
  runApp(const NordVeilApp());
}

/// Root NordVeil application widget.
class NordVeilApp extends StatelessWidget {
  /// Creates the app root.
  const NordVeilApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<ServerRepository>(
          create: (_) => getIt<ServerRepository>(),
        ),
        RepositoryProvider<VpnRepository>(
          create: (_) => getIt<VpnRepository>(),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => getIt<ServerBloc>()..add(const LoadServers()),
          ),
          BlocProvider(
            create: (_) => getIt<VpnBloc>(),
          ),
          BlocProvider(create: (_) => getIt<SettingsBloc>()),
        ],
        child: MaterialApp.router(
          title: 'NordVeil',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.darkTheme,
          darkTheme: AppTheme.darkTheme,
          routerConfig: AppRouter.router,
        ),
      ),
    );
  }
}
