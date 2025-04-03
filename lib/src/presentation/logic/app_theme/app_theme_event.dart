import 'package:flutter/material.dart';
import 'package:melegush/src/presentation/resources/resources.dart';

@immutable
sealed class AppThemeEvent {
  const AppThemeEvent();
}

class AppThemeModeChanged extends AppThemeEvent {
  const AppThemeModeChanged({required this.themeMode});

  final ThemeMode themeMode;
}

class AppThemeColorsChanged extends AppThemeEvent {
  const AppThemeColorsChanged({required this.themeColors});

  final AppThemeColors themeColors;
}
