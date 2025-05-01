import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/presentation.dart';
import 'package:melegush/src/presentation/resources/resources.dart';

import 'bloc_observer.dart';
import 'routes/routes.dart';

class MelegushApp extends StatefulWidget {
  const MelegushApp({super.key});

  static MelegushAppState of(BuildContext context) {
    final state = context.findAncestorStateOfType<MelegushAppState>();
    assert(state != null, 'No MelegushApp found in context!');
    return state!;
  }

  @override
  State<MelegushApp> createState() => MelegushAppState();
}

class MelegushAppState extends State<MelegushApp> {
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey();
  final RouteObserver routeObserver = RouteObserver();
  late final AppRoutes _appRouteGenerator;

  @override
  void initState() {
    super.initState();
    Bloc.observer = AppBlocObserver(navigatorKey);

    final userProfileState = context.read<UserProfileBloc>().state;
    _appRouteGenerator = AppRoutes(navigatorKey: navigatorKey, userAuthorized: userProfileState.isUserAuthorized);

    if (userProfileState.isUserAuthorized) context.read<UserProfileBloc>().add(const FetchUserProfile());
  }

  @override
  void dispose() {
    _appRouteGenerator.dispose();
    super.dispose();
  }

  void _onUserAuthorizedStatusChanged(BuildContext context, UserProfileState state) {
    _appRouteGenerator.userAuthorized = state.isUserAuthorized;
  }

  @override
  Widget build(BuildContext context) {
    final language = context.select<LocalizationBloc, Language>((value) => value.state.selectedLanguage);
    final themeMode = context.select<AppThemeBloc, ThemeMode>((value) => value.state.themeMode);
    final themeColors = context.select<AppThemeBloc, AppThemeColors>((value) => value.state.themeColors);
    final themes = MelegushAppTheme(context);

    return MultiBlocListener(
      listeners: [
        BlocListener<UserProfileBloc, UserProfileState>(
          listenWhen: (previous, current) => previous.isUserAuthorized != current.isUserAuthorized,
          listener: _onUserAuthorizedStatusChanged,
        ),
      ],
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        restorationScopeId: 'melegush_app',
        themeMode: themeMode,
        theme: themes.getLightTheme(themeColors),
        darkTheme: themes.getDarkTheme(themeColors),
        locale: Locale(language.languageCode),
        supportedLocales: AppLocalizations.delegate.supportedLocales,
        routerConfig: _appRouteGenerator.routerConfig,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
      ),
    );
  }
}
