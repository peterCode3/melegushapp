import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:melegush/src/presentation/resources/resources.dart';

class AppThemeColors extends Equatable with Diagnosticable {
  const AppThemeColors({required this.primary, required this.onPrimary});

  final Color primary;
  final Color onPrimary;

  @override
  List<Object?> get props => [primary, onPrimary];

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(ColorProperty('primary', primary));
    properties.add(ColorProperty('onPrimary', onPrimary));
  }
}

class MelegushAppTheme {
  MelegushAppTheme(this.context);

  final BuildContext context;

  static const String defaultFontFamily = 'Poppins';

  static StatusColor get _statusColor {
    return const StatusColor(
      pending: Color(0xFFDEAE00),
      inProgress: Color(0xFFD6720E),
      success: Color(0xFF077C56),
      warning: Color(0xFF32ADE6),
    );
  }

  static final AppThemeColors defaultThemeColor = availableThemeColors.first;

  static final availableThemeColors = [
    const AppThemeColors(primary: Color(0xFF357EEE), onPrimary: Color(0xFFFFFFFF)),
    const AppThemeColors(primary: Color(0xFF0064FF), onPrimary: Color(0xFFFFFFFF)),
    const AppThemeColors(primary: Color(0xFF7635DC), onPrimary: Color(0xFFFFFFFF)),
    const AppThemeColors(primary: Color(0xFF00AB55), onPrimary: Color(0xFFFFFFFF)),
    const AppThemeColors(primary: Color(0xFFFDA92D), onPrimary: Color(0xFF000000)),
    const AppThemeColors(primary: Color(0xFFFF3030), onPrimary: Color(0xFFFFFFFF)),
  ];

  ThemeData getLightTheme(AppThemeColors appColorScheme) {
    final mediaQuerySize = MediaQuery.sizeOf(context);
    final mediaQueryPadding = MediaQuery.paddingOf(context);

    final colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: appColorScheme.primary,
      onPrimary: appColorScheme.onPrimary,
      primaryContainer: Color.alphaBlend(appColorScheme.primary.withAlpha(50), Colors.white),
      onPrimaryContainer: Color.alphaBlend(appColorScheme.primary.withAlpha(200), Colors.black),
      secondary: const Color(0xFF00B8D9),
      onSecondary: const Color(0xFF111111),
      error: const Color(0xFFF62F2F),
      onError: const Color(0xFFFFFFFF),
      surface: const Color(0xFFF9FAFB),
      onSurface: const Color(0xFF212B36),
      surfaceContainerLowest: const Color(0xFFFFFFFF),
      surfaceContainerLow: const Color(0xFFF5F7FC),
      surfaceContainer: const Color(0xFFEDEFF2),
      surfaceContainerHigh: const Color(0xFFE9ECEE),
      surfaceContainerHighest: const Color(0xFFE3E7EA),
      onSurfaceVariant: const Color(0xFF637381),
      outline: const Color(0xFFEDEDED),
      outlineVariant: const Color(0xFFCFCFD0),
      surfaceTint: Colors.transparent,
      shadow: const Color(0x262E2212),
    );

    return _getTheme(colorScheme, mediaQuerySize, mediaQueryPadding);
  }

  ThemeData getDarkTheme(AppThemeColors appColorScheme) {
    final mediaQuerySize = MediaQuery.sizeOf(context);
    final mediaQueryPadding = MediaQuery.paddingOf(context);

    final colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: appColorScheme.primary,
      onPrimary: appColorScheme.onPrimary,
      primaryContainer: Color.alphaBlend(appColorScheme.primary.withAlpha(80), Colors.black),
      onPrimaryContainer: Color.alphaBlend(appColorScheme.primary.withAlpha(200), Colors.white),
      secondary: const Color(0xFF00B8D9),
      onSecondary: const Color(0xFF111111),
      error: const Color(0xFFEC3E33),
      onError: const Color(0xFFFFFFFF),
      surface: const Color(0xFF171C23),
      onSurface: const Color(0xFFFFFFFF),
      surfaceContainerLowest: const Color(0xFF121212),
      surfaceContainerLow: const Color(0xFF1D242C),
      surfaceContainer: const Color(0xFF232B35),
      surfaceContainerHigh: const Color(0xFF2A323A),
      surfaceContainerHighest: const Color(0xFF313942),
      onSurfaceVariant: const Color(0xFF919EAB),
      outline: const Color(0xFF343B45),
      outlineVariant: const Color(0xFF45505C),
      surfaceTint: Colors.transparent,
      shadow: const Color(0x122E2212),
    );

    return _getTheme(colorScheme, mediaQuerySize, mediaQueryPadding);
  }

  ThemeData _getTheme(ColorScheme colorScheme, Size mediaQuerySize, EdgeInsets mediaQueryPadding) {
    return ThemeData(
      colorScheme: colorScheme,
      fontFamily: defaultFontFamily,
      extensions: {_statusColor},
      shadowColor: colorScheme.shadow,
      hintColor: colorScheme.onSurfaceVariant,
      disabledColor: colorScheme.onSurface.withAlpha(100),
      canvasColor: colorScheme.surface,
      textTheme: _textTheme(colorScheme),
      filledButtonTheme: FilledButtonThemeData(style: FilledButtonDefaultStyle(colorScheme)),
      elevatedButtonTheme: ElevatedButtonThemeData(style: ElevatedButtonDefaultStyle(colorScheme)),
      outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButtonDefaultStyle(colorScheme)),
      textButtonTheme: TextButtonThemeData(style: TextButtonDefaultStyle(colorScheme)),
      dividerTheme: DividerThemeData(color: colorScheme.outline, space: 1, thickness: 1),
      appBarTheme: _appBarTheme(colorScheme),
      inputDecorationTheme: _inputDecorationTheme(colorScheme),
      checkboxTheme: _checkboxThemeData(colorScheme),
      radioTheme: _radioThemeData(colorScheme),
      cardTheme: _cardThemeData(colorScheme),
      floatingActionButtonTheme: _floatingActionButtonTheme(colorScheme),
      dialogTheme: _dialogTheme(colorScheme),
      listTileTheme: _listTileThemeData(colorScheme),
      expansionTileTheme: _expansionTileThemeData(colorScheme),
      bottomSheetTheme: _bottomSheetThemeData(colorScheme, mediaQuerySize, mediaQueryPadding),
      chipTheme: _chipThemeData(colorScheme),
      drawerTheme: _drawerThemeData(colorScheme),
      dataTableTheme: _dataTableThemeData(colorScheme),
      tooltipTheme: _tooltipThemeData(colorScheme),
      datePickerTheme: _datePickerThemeData(colorScheme),
    );
  }

  TextTheme _textTheme(ColorScheme colorScheme) {
    return const TextTheme(
      displayLarge: TextStyle(fontSize: 40, fontWeight: FontWeight.w700, letterSpacing: -0.25, height: 1.2),
      displayMedium: TextStyle(fontSize: 36, fontWeight: FontWeight.w700, letterSpacing: 0.0, height: 1.2),
      displaySmall: TextStyle(fontSize: 32, fontWeight: FontWeight.w700, letterSpacing: 0.0, height: 1.2),
      headlineLarge: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, letterSpacing: 0.0, height: 1.2),
      headlineMedium: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, letterSpacing: 0.0, height: 1.2),
      headlineSmall: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: 0.0, height: 1.2),
      titleLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, letterSpacing: 0.0, height: 1.2),
      titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, letterSpacing: 0.15, height: 1.2),
      titleSmall: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 0.1, height: 1.2),
      labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 0.1, height: 1.2),
      labelMedium: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.5, height: 1.2),
      labelSmall: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, letterSpacing: 0.5, height: 1.2),
      bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, letterSpacing: 0.5, height: 1.5),
      bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, letterSpacing: 0.25, height: 1.5),
      bodySmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, letterSpacing: 0.4, height: 1.5),
    );
  }

  CardThemeData _cardThemeData(ColorScheme colorScheme) {
    return CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: colorScheme.surfaceContainerLowest,
      shape: Shapes.medium.copyWith(side: BorderSide(color: colorScheme.outline)),
    );
  }

  AppBarTheme _appBarTheme(ColorScheme colorScheme) {
    return AppBarTheme(
      titleSpacing: 4,
      centerTitle: true,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: ThemeData.estimateBrightnessForColor(colorScheme.onSurface),
        statusBarBrightness: ThemeData.estimateBrightnessForColor(colorScheme.surfaceContainer),
      ),
      backgroundColor: Colors.transparent,
      foregroundColor: colorScheme.onSurface,
    );
  }

  InputDecorationTheme _inputDecorationTheme(ColorScheme colorScheme) {
    final border = WidgetStateInputBorder.resolveWith((states) {
      final defaultBorder = OutlineInputBorder(
        borderRadius: ShapeBorderRadius.medium,
        borderSide: BorderSide(color: colorScheme.outline),
      );

      if (states.contains(WidgetState.error)) {
        if (states.contains(WidgetState.hovered)) {
          return defaultBorder.copyWith(borderSide: BorderSide(color: colorScheme.errorContainer, width: 2.0));
        }
        if (states.contains(WidgetState.focused)) {
          return defaultBorder.copyWith(borderSide: BorderSide(color: colorScheme.error, width: 2.0));
        }
        return defaultBorder.copyWith(borderSide: BorderSide(color: colorScheme.error));
      }

      if (states.contains(WidgetState.focused)) {
        return defaultBorder.copyWith(borderSide: BorderSide(color: colorScheme.primary, width: 2.0));
      }

      return defaultBorder;
    });

    final iconColor = WidgetStateColor.resolveWith((states) {
      if (states.contains(WidgetState.error)) return colorScheme.error;
      if (states.contains(WidgetState.focused)) return colorScheme.onPrimaryContainer;
      return colorScheme.onSurfaceVariant;
    });

    final fillColor = WidgetStateColor.resolveWith((states) {
      if (states.contains(WidgetState.disabled)) {
        return colorScheme.onSurface.withValues(alpha: 0.1);
      }
      return colorScheme.surfaceContainerLowest;
    });

    return InputDecorationTheme(
      constraints: LayoutConstraints.formField,
      contentPadding: const EdgeInsets.all(Spacing.normal),
      hintStyle: TextStyle(fontSize: 14, color: colorScheme.onSurfaceVariant, fontWeight: FontWeight.w400),
      border: border,
      errorMaxLines: 3,
      helperMaxLines: 3,
      suffixIconColor: iconColor,
      prefixIconColor: iconColor,
      floatingLabelAlignment: FloatingLabelAlignment.start,
      floatingLabelBehavior: FloatingLabelBehavior.always,
      fillColor: fillColor,
      filled: true,
    );
  }

  CheckboxThemeData _checkboxThemeData(ColorScheme colorScheme) {
    return const CheckboxThemeData(splashRadius: 24, shape: Shapes.extraSmall);
  }

  RadioThemeData _radioThemeData(ColorScheme colorScheme) {
    return const RadioThemeData(splashRadius: 24);
  }

  FloatingActionButtonThemeData _floatingActionButtonTheme(ColorScheme colorScheme) {
    return const FloatingActionButtonThemeData(shape: CircleBorder());
  }

  DialogThemeData _dialogTheme(ColorScheme colorScheme) {
    return DialogThemeData(
      clipBehavior: Clip.antiAlias,
      shape: Shapes.normal.copyWith(side: BorderSide(color: colorScheme.outlineVariant)),
      backgroundColor: colorScheme.surfaceContainerLow,
      insetPadding: const EdgeInsets.symmetric(vertical: Spacing.xLarge, horizontal: Spacing.xxLarge),
    );
  }

  ListTileThemeData _listTileThemeData(ColorScheme colorScheme) {
    return ListTileThemeData(
      selectedTileColor: colorScheme.primaryContainer,
      selectedColor: colorScheme.onPrimaryContainer,
    );
  }

  ExpansionTileThemeData _expansionTileThemeData(ColorScheme colorScheme) {
    return const ExpansionTileThemeData(
      clipBehavior: Clip.antiAlias,
      childrenPadding: EdgeInsetsDirectional.fromSTEB(Spacing.normal, Spacing.small, Spacing.normal, Spacing.normal),
      shape: RoundedRectangleBorder(),
      collapsedShape: RoundedRectangleBorder(),
    );
  }

  BottomSheetThemeData _bottomSheetThemeData(
    ColorScheme colorScheme,
    Size mediaQuerySize,
    EdgeInsets mediaQueryPadding,
  ) {
    final double maxHeight = mediaQuerySize.height - mediaQueryPadding.top - Spacing.xxxLarge;

    return BottomSheetThemeData(
      clipBehavior: Clip.antiAlias,
      backgroundColor: colorScheme.surface,
      modalBackgroundColor: colorScheme.surface,
      dragHandleColor: colorScheme.outline,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: ShapeCornerRadius.normal)),
      constraints: LayoutConstraints.compat.copyWith(maxHeight: maxHeight),
      dragHandleSize: const Size(84, 4),
    );
  }

  ChipThemeData _chipThemeData(ColorScheme colorScheme) {
    return ChipThemeData(
      shape: const StadiumBorder(),
      side: BorderSide.none,
      backgroundColor: colorScheme.surfaceContainerHigh,
      selectedColor: colorScheme.primary,
      labelStyle: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        inherit: true,
        color: WidgetStateColor.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colorScheme.onPrimary;
          }
          return colorScheme.onSurface;
        }),
      ),
    );
  }

  DrawerThemeData _drawerThemeData(ColorScheme colorScheme) {
    return DrawerThemeData(
      backgroundColor: colorScheme.surface,
      scrimColor: colorScheme.primary.withValues(alpha: 0.05),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadiusDirectional.horizontal(end: ShapeCornerRadius.normal),
      ),
      endShape: const RoundedRectangleBorder(
        borderRadius: BorderRadiusDirectional.horizontal(start: ShapeCornerRadius.normal),
      ),
    );
  }

  DataTableThemeData _dataTableThemeData(ColorScheme colorScheme) {
    return DataTableThemeData(
      headingRowHeight: 56,
      dataRowMinHeight: 40,
      dataRowMaxHeight: 56,
      headingRowColor: WidgetStateProperty.all(colorScheme.primaryContainer),
      headingRowAlignment: MainAxisAlignment.spaceBetween,
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        border: Border(bottom: BorderSide(color: colorScheme.outlineVariant)),
      ),
      columnSpacing: Spacing.xLarge,
      horizontalMargin: Spacing.medium,
    );
  }

  TooltipThemeData _tooltipThemeData(ColorScheme colorScheme) {
    return TooltipThemeData(
      decoration: ShapeDecoration(shape: const StadiumBorder(), color: colorScheme.primaryContainer),
      textStyle: TextStyle(color: colorScheme.onPrimaryContainer),
    );
  }

  DatePickerThemeData _datePickerThemeData(ColorScheme colorScheme) {
    return DatePickerThemeData(
      headerBackgroundColor: colorScheme.primaryContainer,
      headerForegroundColor: colorScheme.onPrimaryContainer,
    );
  }
}
