import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/logic/app_theme.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

class ThemeSettingsScreen extends StatelessWidget {
  const ThemeSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final mediaQueryPadding = context.mediaQueryPadding;
    final margin = AdaptiveLayout.marginOf(context);
    final spacing = AdaptiveLayout.spacingOf(context);

    return Scaffold(
      appBar: const AppToolbar(title: Text('Theme Settings')),
      body: Column(
        children: [
          const Gap(Spacing.normal),
          SafeArea(
            top: false,
            bottom: false,
            minimum: EdgeInsets.symmetric(horizontal: margin),
            child: const _ThemeModeOptions(),
          ),
          Gap(spacing),
          SafeArea(
            top: false,
            bottom: false,
            minimum: EdgeInsets.symmetric(horizontal: margin),
            child: const _ColorOptions(),
          ),
          Gap(mediaQueryPadding.bottom + Spacing.normal),
        ],
      ),
    );
  }
}

class _ThemeModeOptions extends StatelessWidget {
  const _ThemeModeOptions();

  @override
  Widget build(BuildContext context) {
    final textTheme = context.theme.textTheme;
    final spacing = AdaptiveLayout.spacingOf(context);

    return CompatConstrainedBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Spacing.small,
        children: [
          Text('Mode', style: textTheme.bodyLarge),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: spacing,
            children: [
              Expanded(
                child: _ThemeOptions(
                  mode: ThemeMode.light,
                  label: 'Light',
                  icon: SvgIcons.lightMode,
                  onPressed: () {
                    context.read<AppThemeBloc>().add(const AppThemeModeChanged(themeMode: ThemeMode.light));
                  },
                ),
              ),
              Expanded(
                child: _ThemeOptions(
                  mode: ThemeMode.dark,
                  label: 'Dark',
                  icon: SvgIcons.darkMode,
                  onPressed: () {
                    context.read<AppThemeBloc>().add(const AppThemeModeChanged(themeMode: ThemeMode.dark));
                  },
                ),
              ),
              Expanded(
                child: _ThemeOptions(
                  mode: ThemeMode.system,
                  label: 'System',
                  icon: SvgIcons.systemMode,
                  onPressed: () {
                    context.read<AppThemeBloc>().add(const AppThemeModeChanged(themeMode: ThemeMode.system));
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ColorOptions extends StatelessWidget {
  const _ColorOptions();

  @override
  Widget build(BuildContext context) {
    final textTheme = context.theme.textTheme;
    final spacing = AdaptiveLayout.spacingOf(context);

    final colorOptions = MelegushAppTheme.availableThemeColors;

    return CompatConstrainedBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Spacing.small,
        children: [
          Text('Colors', style: textTheme.bodyLarge),
          GridView.builder(
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 80,
              mainAxisSpacing: spacing,
              crossAxisSpacing: spacing,
              childAspectRatio: 1.25,
            ),
            itemCount: colorOptions.length,
            itemBuilder: (context, index) {
              final themeColors = colorOptions[index];
              return _ThemeColorOption(
                themeColors: themeColors,
                onPressed: () {
                  context.read<AppThemeBloc>().add(AppThemeColorsChanged(themeColors: themeColors));
                },
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ThemeOptions extends StatelessWidget {
  const _ThemeOptions({required this.mode, required this.label, required this.icon, required this.onPressed});

  final ThemeMode mode;
  final String label;
  final String icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final bool selected = context.select<AppThemeBloc, bool>((value) => value.state.themeMode == mode);

    Color effectiveBackgroundColor = selected ? colorScheme.primaryContainer : colorScheme.surfaceContainer;
    Color effectiveForegroundColor = selected ? colorScheme.onPrimaryContainer : colorScheme.onSurface;
    Color effectiveOutlineColor = selected ? colorScheme.primary : colorScheme.outline;

    return Card(
      color: effectiveBackgroundColor,
      shape: Shapes.medium.copyWith(side: BorderSide(color: effectiveOutlineColor, width: 2)),
      child: InkWell(
        borderRadius: ShapeBorderRadius.medium,
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Spacing.small, vertical: Spacing.medium),
          child: Column(
            spacing: Spacing.xSmall,
            children: [
              SvgIcon(icon, color: effectiveForegroundColor, size: 32),
              Text(label, style: textTheme.labelMedium?.copyWith(color: effectiveForegroundColor)),
            ],
          ),
        ),
      ),
    );
  }
}

class _ThemeColorOption extends StatelessWidget {
  const _ThemeColorOption({required this.themeColors, required this.onPressed});

  final AppThemeColors themeColors;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final bool selected = context.select<AppThemeBloc, bool>(
      (value) => value.state.themeColors.primary == themeColors.primary,
    );

    Color effectiveBackgroundColor = themeColors.primary;
    Color effectiveForegroundColor = themeColors.onPrimary;
    Color effectiveOutlineColor = selected ? colorScheme.onPrimaryContainer : colorScheme.outline;

    return Card(
      color: effectiveBackgroundColor,
      shape: Shapes.medium.copyWith(side: BorderSide(color: effectiveOutlineColor, width: 2)),
      child: InkWell(
        borderRadius: ShapeBorderRadius.medium,
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Spacing.small, vertical: Spacing.medium),
          child: Center(
            child: Visibility(visible: selected, child: SvgIcon(SvgIcons.check, color: effectiveForegroundColor)),
          ),
        ),
      ),
    );
  }
}
