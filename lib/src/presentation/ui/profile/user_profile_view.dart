import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/logic/user_profile.dart';
import 'package:melegush/src/presentation/resources/assets.dart';
import 'package:melegush/src/presentation/ui/profile/change_password_sheet.dart';
import 'package:melegush/src/presentation/ui/profile/language_setting_sheet.dart';
import 'package:melegush/src/presentation/ui/profile/my_profile_sheet.dart';
import 'package:melegush/src/presentation/ui/profile/theme_settings_sheet.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

import 'logout_sheet.dart';

class UserProfileView extends StatelessWidget {
  const UserProfileView({super.key});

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

  Future<void> _openEditProfile(BuildContext context) async {
    await showCommonBottomSheet<bool>(context: context, builder: (context) => const MyProfileSheet());
  }

  Future<void> _openChangePassword(BuildContext context) async {
    await showCommonBottomSheet<bool>(context: context, builder: (context) => const ChangePasswordSheet());
  }

  Future<void> _openLogoutSheet(BuildContext context) async {
    final result = await showCommonBottomSheet<bool>(
      context: context,
      isScrollControlled: false,
      showDragHandle: false,
      builder: (context) => const LogoutSheet(),
    );
    if ((result ?? false) && context.mounted) {
      context.read<UserProfileBloc>().add(const UserLoggedOut());
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme) = context.theme;

    return CustomScrollView(
      slivers: [
        const SliverPinnedHeader(child: _ProfileHeader()),
        SliverSafeArea(
          top: false,
          bottom: false,
          minimum: const EdgeInsets.fromLTRB(Spacing.normal, Spacing.xxxLarge, Spacing.normal, Spacing.normal),
          sliver: SliverToBoxAdapter(
            child: CompatConstrainedBox(
              child: Column(
                spacing: Spacing.normal,
                children: [
                  _ProfileMenuTile(
                    icon: ProfileMenuIcons.myProfile,
                    title: 'My Profile',
                    onPressed: () => _openEditProfile(context),
                  ),
                  _ProfileMenuTile(
                    icon: ProfileMenuIcons.changePassword,
                    title: 'Change Password',
                    onPressed: () => _openChangePassword(context),
                  ),
                  _ProfileMenuTile(
                    icon: ProfileMenuIcons.language,
                    title: 'Language',
                    onPressed: () => _openLanguageSettings(context),
                  ),
                  _ProfileMenuTile(
                    icon: ProfileMenuIcons.theme,
                    title: 'Theme',
                    onPressed: () => _openThemeSettings(context),
                  ),
                  _ProfileMenuTile(
                    icon: ProfileMenuIcons.logout,
                    title: 'Logout',
                    onPressed: () => _openLogoutSheet(context),
                    foregroundColor: colorScheme.error,
                    autoImplyTrailing: false,
                  ),
                ],
              ),
            ),
          ),
        ),
        SliverGap(context.mediaQueryPadding.bottom),
      ],
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader();

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final mediaQueryPadding = context.mediaQueryPadding;

    final userProfile = context.select<UserProfileBloc, UserProfileData?>((value) => value.state.data);

    return Column(
      spacing: Spacing.small,
      children: [
        SizedBox(
          height: mediaQueryPadding.top + 120 + 56,
          child: Stack(
            children: [
              Positioned.fill(
                bottom: 56,
                child: Material(
                  color: colorScheme.primary,
                  clipBehavior: Clip.antiAlias,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return Stack(
                        children: [
                          PositionedDirectional(
                            top: 0,
                            start: constraints.maxWidth - 180,
                            child: const SvgImageFromAsset(
                              VectorImages.headerDecoration,
                              alignment: Alignment(0.5, 0),
                              width: 240,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: CircleAvatar(
                  radius: 56,
                  backgroundColor: colorScheme.surface,
                  child: const UserAvatarView(size: 52 * 2),
                ),
              ),
            ],
          ),
        ),
        Column(
          spacing: Spacing.xSmall,
          children: [
            Text(userProfile?.fullName ?? '-', style: textTheme.titleLarge?.copyWith(color: colorScheme.primary)),
            Text(userProfile?.username ?? '-', style: TextStyle(color: colorScheme.onSurfaceVariant)),
          ],
        ),
      ],
    );
  }
}

class _ProfileMenuTile extends StatelessWidget {
  const _ProfileMenuTile({
    required this.icon,
    required this.title,
    required this.onPressed,
    this.foregroundColor,
    this.autoImplyTrailing = true,
  });

  final String icon;
  final String title;
  final VoidCallback onPressed;
  final Color? foregroundColor;
  final bool autoImplyTrailing;

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = Theme.of(context);

    Widget? trailing;
    if (autoImplyTrailing) {
      trailing = SvgIcon(SvgIcons.arrowNext, color: colorScheme.onSurface);
    }

    return ListTile(
      shape: Shapes.medium.copyWith(side: BorderSide(color: colorScheme.outline)),
      tileColor: colorScheme.surfaceContainerLowest,
      contentPadding: const EdgeInsetsDirectional.fromSTEB(
        Spacing.normal,
        Spacing.xSmall,
        Spacing.small,
        Spacing.xSmall,
      ),
      titleTextStyle: textTheme.labelLarge,
      visualDensity: VisualDensity.comfortable,
      leadingAndTrailingTextStyle: textTheme.bodyMedium,
      iconColor: foregroundColor ?? colorScheme.onPrimaryContainer,
      textColor: foregroundColor,
      onTap: onPressed,
      leading: SvgIcon(icon),
      title: Text(title),
      trailing: trailing,
    );
  }
}
