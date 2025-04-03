import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:melegush/src/presentation/resources/resources.dart';

import 'app_theme_event.dart';
import 'app_theme_state.dart';

final class AppThemeBloc extends Bloc<AppThemeEvent, AppThemeState> with HydratedMixin {
  AppThemeBloc(super.initialState) {
    hydrate();

    on<AppThemeModeChanged>(_onThemeModeChanged);
    on<AppThemeColorsChanged>(_onThemeColorsChanged);
  }

  FutureOr<void> _onThemeModeChanged(AppThemeModeChanged event, Emitter<AppThemeState> emit) {
    emit(state.copyWith(themeMode: event.themeMode));
  }

  FutureOr<void> _onThemeColorsChanged(AppThemeColorsChanged event, Emitter<AppThemeState> emit) {
    emit(state.copyWith(themeColors: event.themeColors));
  }

  @override
  AppThemeState? fromJson(Map<String, dynamic> json) {
    if (json case {'themeMode': String themeMode, 'themeColors': Map<String, dynamic> themeColors}) {
      return AppThemeState(
        themeMode: ThemeMode.values.byName(themeMode),
        themeColors: AppThemeColors(
          primary: Color(themeColors['primary'] as int),
          onPrimary: Color(themeColors['onPrimary'] as int),
        ),
      );
    }
    return null;
  }

  @override
  Map<String, dynamic>? toJson(AppThemeState state) {
    return {
      'themeMode': state.themeMode.name,
      'themeColors': {
        'primary': state.themeColors.primary.toARGB32(),
        'onPrimary': state.themeColors.onPrimary.toARGB32(),
      },
    };
  }
}
