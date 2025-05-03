import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/logic/user_profile.dart';
import 'package:melegush/src/presentation/resources/assets.dart';
import 'package:melegush/src/presentation/ui/settings/widgets/language_setting_sheet.dart';
import 'package:melegush/src/presentation/ui/settings/widgets/theme_settings_sheet.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

class ProfileMenuButton extends StatelessWidget {
  const ProfileMenuButton({super.key});

  void _openProfileMenuSheet(BuildContext context) {
    showCommonBottomSheet<void>(
      context: context,
      isScrollControlled: false,
      builder: (context) => const _ProfileMenuSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return UserAvatarView(onPressed: () => _openProfileMenuSheet(context));
  }
}

class _ProfileMenuSheet extends StatelessWidget {
  const _ProfileMenuSheet({super.key});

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

  Future<void> _showLogoutSheet(BuildContext context) async {
    final result = await showCommonBottomSheet<bool>(
      context: context,
      isScrollControlled: false,
      builder: (context) => const LogoutSheet(),
    );
    if ((result ?? false) && context.mounted) {
      context.read<UserProfileBloc>().add(const UserLoggedOut());
    }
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
      MenuTile(
        title: Text(localizations.logoutMenuLabel),
        icon: const SvgIcon(SvgIcons.logout),
        color: context.colorScheme.error,
        onPressed: () => _showLogoutSheet(context),
        autoImplyTrailing: false,
      ),
    ];

    return BottomSheetLayout(
      header: const SafeArea(
        top: false,
        bottom: false,
        minimum: EdgeInsets.all(Spacing.medium),
        child: _ProfileHeader(),
      ),
      content: CustomScrollView(
        shrinkWrap: true,
        slivers: [
          const SliverGap(Spacing.medium),
          SliverSafeArea(
            top: false,
            bottom: false,
            minimum: const EdgeInsets.symmetric(horizontal: Spacing.medium),
            sliver: SliverList.separated(
              itemCount: menuItems.length,
              separatorBuilder: (context, index) => const Gap(Spacing.small),
              itemBuilder: (context, index) => menuItems[index],
            ),
          ),
          SliverGap(mediaQueryPadding.bottom + Spacing.medium),
        ],
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader();

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;

    UserProfileData? userData = context.select<UserProfileBloc, UserProfileData?>((bloc) => bloc.state.data);

    Widget content;
    if (userData != null) {
      content = Row(
        spacing: Spacing.medium,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const UserAvatarView(),
          Expanded(
            child: Column(
              spacing: Spacing.xSmall,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(userData.fullName, style: textTheme.titleMedium),
                Text(userData.username, style: textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant)),
                Text(userData.email, style: textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant)),
              ],
            ),
          ),
        ],
      );
    } else {
      content = Row(
        spacing: Spacing.medium,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CommonShimmer(child: CircleAvatar(radius: 24)),
          Expanded(
            child: Column(
              spacing: Spacing.xSmall,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextShimmer(style: textTheme.titleMedium, width: 160),
                TextShimmer(style: textTheme.bodyMedium, width: 120),
                TextShimmer(style: textTheme.bodyMedium, width: 120),
              ],
            ),
          ),
        ],
      );
    }

    return Card(
      elevation: 0,
      color: colorScheme.surfaceContainer,
      child: Padding(padding: const EdgeInsets.all(Spacing.medium), child: content),
    );
  }
}
