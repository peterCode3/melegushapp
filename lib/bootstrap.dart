import 'dart:async';

import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/presentation.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:path_provider/path_provider.dart';

import 'src/core/core.dart';
import 'src/utils/log.dart';

typedef AsyncAppBuilder = FutureOr<Widget> Function();

Future<void> bootstrap(AsyncAppBuilder builder) async {
  return runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();

      final dependencyHelper = DependencyHelper.instance;
      await dependencyHelper.initialize();
      await _configureHydratedBloc();

      _configureSystemUi().ignore();

      final app = await builder();
      runApp(
        MultiRepositoryProvider(
          providers: [
            RepositoryProvider(
              create: (context) {
                return AuthRepository(localStorageService: dependencyHelper.get(), apiService: dependencyHelper.get());
              },
              dispose: (value) => value.dispose(),
            ),
            RepositoryProvider(
              create: (context) {
                return LogisticRepository(apiService: dependencyHelper.get());
              },
              dispose: (value) => value.dispose(),
            ),
            RepositoryProvider(
              create: (context) {
                return DashboardRepository(apiService: dependencyHelper.get());
              },
              dispose: (value) => value.dispose(),
            ),
            RepositoryProvider(
              create: (context) {
                return CommonRepository(
                  localStorageService: dependencyHelper.get(),
                  environment: dependencyHelper.get(),
                );
              },
              dispose: (value) => value.dispose(),
            ),
            RepositoryProvider(
              create: (context) {
                return UserRepository(apiService: dependencyHelper.get());
              },
              dispose: (value) => value.dispose(),
            ),
            RepositoryProvider(
              create: (context) {
                return ShipmentRepository(apiService: dependencyHelper.get());
              },
              dispose: (value) => value.dispose(),
            ),
            RepositoryProvider(
              create: (context) {
                return FinanceRepository(apiService: dependencyHelper.get());
              },
              dispose: (value) => value.dispose(),
            ),
          ],
          child: MultiBlocProvider(
            providers: [
              BlocProvider(
                create: (context) {
                  return LocalizationBloc.fromSystem(
                    localizationsDelegate: AppLocalizations.delegate,
                    commonRepository: RepositoryProvider.of(context),
                  );
                },
              ),
              BlocProvider(
                create: (context) {
                  return AppThemeBloc(
                    AppThemeState(themeMode: ThemeMode.system, themeColors: MelegushAppTheme.defaultThemeColor),
                  );
                },
              ),
              BlocProvider(
                create: (context) {
                  return UserProfileBloc(authRepository: RepositoryProvider.of(context));
                },
              ),
            ],
            child: AdaptiveLayout.fromView(child: app),
          ),
        ),
      );
    },
    (error, stackTrace) {
      Log.debug(error);
      Log.debug(stackTrace);
    },
  );
}

Future<void> _configureSystemUi() async {
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarContrastEnforced: false,
      systemStatusBarContrastEnforced: false,
    ),
  );
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
}

Future<void> _configureHydratedBloc() async {
  final temporaryDirectory = await getTemporaryDirectory();
  HydratedBloc.storage = await HydratedStorage.build(
    storageDirectory: HydratedStorageDirectory(temporaryDirectory.path),
  );
}
