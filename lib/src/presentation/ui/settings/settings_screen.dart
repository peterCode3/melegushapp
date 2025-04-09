import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/presentation.dart';
import 'package:melegush/src/presentation/resources/assets.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

import 'widgets/language_setting_sheet.dart';
import 'widgets/theme_settings_sheet.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _openThemeSettings(BuildContext context) {
    showCommonBottomSheet<void>(
      context: context,
      isScrollControlled: false,
      builder: (context) => const ThemeSettingsSheet(),
    );
  }

  void _openLanguageSettings(BuildContext context) {
    showCommonBottomSheet<void>(
      context: context,
      isScrollControlled: false,
      builder: (context) => const LanguageSettingSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = context.localizations;
    final mediaQueryPadding = context.mediaQueryPadding;

    final menuItems = [
      MenuTile(
        title: Text(localizations.themeSettingsMenuLabel),
        icon: const SvgIcon(SvgIcons.theme),
        onPressed: () => _openThemeSettings(context),
      ),
      MenuTile(
        title: Text(localizations.languageMenuLabel),
        icon: const SvgIcon(SvgIcons.language),
        onPressed: () => _openLanguageSettings(context),
      ),
    ];
    return Scaffold(
      appBar: AppToolbar(leading: const MainDrawerButton(), title: Text(localizations.settingsScreenTitle)),
      body: CustomScrollView(
        slivers: [
          const SliverGap(Spacing.medium),
          SliverSafeArea(
            top: false,
            bottom: false,
            minimum: const EdgeInsets.symmetric(horizontal: Spacing.medium),
            sliver: SliverList.separated(
              itemCount: menuItems.length,
              separatorBuilder: (context, index) => const Gap(Spacing.small),
              itemBuilder: (context, index) {
                return CompatConstrainedBox(child: menuItems[index]);
              },
            ),
          ),
          SliverGap(mediaQueryPadding.bottom + Spacing.medium),
        ],
      ),
    );
  }
}
