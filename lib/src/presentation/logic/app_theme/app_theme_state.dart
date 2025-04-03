import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:melegush/src/presentation/resources/resources.dart';

class AppThemeState extends Equatable {
  const AppThemeState({required this.themeMode, required this.themeColors});

  final ThemeMode themeMode;
  final AppThemeColors themeColors;

  @override
  List<Object?> get props => [themeMode, themeColors];

  AppThemeState copyWith({ThemeMode? themeMode, AppThemeColors? themeColors}) {
    return AppThemeState(themeMode: themeMode ?? this.themeMode, themeColors: themeColors ?? this.themeColors);
  }
}
