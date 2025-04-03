import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/presentation.dart';
import 'package:melegush/src/presentation/resources/assets.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final localizations = context.localizations;
    final mediaQueryPadding = context.mediaQueryPadding;
    final double margin = AdaptiveLayout.marginOf(context);
    final double spacing = AdaptiveLayout.spacingOf(context);

    final menuItems = [
      MenuTile(
        title: const Text('Theme settings'),
        icon: const SvgIcon(SvgIcons.theme),
        onPressed: () => context.go('/settings/theme-settings'),
      ),
      MenuTile(
        title: const Text('Language'),
        icon: const SvgIcon(SvgIcons.language),
        onPressed: () => context.go('/settings/language'),
      ),
    ];
    return Scaffold(
      appBar: const AppToolbar(leading: MainDrawerButton(), title: Text('Settings')),
      body: CustomScrollView(
        slivers: [
          SliverGap(spacing),
          SliverSafeArea(
            top: false,
            bottom: false,
            minimum: EdgeInsets.symmetric(horizontal: margin),
            sliver: SliverList.separated(
              itemCount: menuItems.length,
              separatorBuilder: (context, index) => const Gap(Spacing.small),
              itemBuilder: (context, index) {
                return CompatConstrainedBox(child: menuItems[index]);
              },
            ),
          ),
          SliverGap(mediaQueryPadding.bottom + spacing),
        ],
      ),
    );
  }
}
