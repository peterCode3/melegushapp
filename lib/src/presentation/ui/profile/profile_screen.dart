import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/presentation.dart';
import 'package:melegush/src/presentation/resources/assets.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

import 'change_password/change_password_sheet.dart';
import 'edit_profile/edit_profile_sheet.dart';
import 'widgets/logout_sheet.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _openEditProfile(BuildContext context) async {
    await showCommonBottomSheet<bool>(context: context, builder: (context) => const EditProfileSheet());
  }

  Future<void> _openChangePassword(BuildContext context) async {
    await showCommonBottomSheet<bool>(context: context, builder: (context) => const ChangePasswordSheet());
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

    final userPermissions = context.select<UserProfileBloc, List<String>>((bloc) => bloc.state.data?.permissions ?? []);
    final isSuperUser = context.select<UserProfileBloc, bool>((bloc) => bloc.state.data?.isSuperuser ?? false);

    bool hasPermission(String permissionName) {
      if (isSuperUser) return true;
      final permissionRegex = RegExp(permissionName, caseSensitive: false);
      return userPermissions.any(permissionRegex.hasMatch);
    }

    final menuItems = [
      if (hasPermission('user.change_profile')) ...[
        MenuTile(
          title: Text(localizations.editProfileMenuLabel),
          icon: const SvgIcon(SvgIcons.editProfile),
          onPressed: () => _openEditProfile(context),
        ),
        MenuTile(
          title: Text(localizations.changePasswordMenuLabel),
          icon: const SvgIcon(SvgIcons.password),
          onPressed: () => _openChangePassword(context),
        ),
      ],
      MenuTile(
        title: Text(localizations.logoutMenuLabel),
        icon: const SvgIcon(SvgIcons.logout),
        color: context.colorScheme.error,
        onPressed: () => _showLogoutSheet(context),
      ),
    ];
    return Scaffold(
      appBar: const AppToolbar(leading: MainDrawerButton()),
      body: CustomScrollView(
        slivers: [
          const SliverGap(Spacing.medium),
          const SliverSafeArea(
            top: false,
            bottom: false,
            minimum: EdgeInsets.symmetric(horizontal: Spacing.medium),
            sliver: SliverToBoxAdapter(child: CompatConstrainedBox(child: _ProfileHeader())),
          ),
          const SliverGap(Spacing.medium),
          SliverMenuList(items: menuItems),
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
        children: [
          const UserAvatarView(),
          Expanded(
            child: Column(
              spacing: Spacing.xSmall,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(userData.fullName, style: textTheme.titleMedium),
                Text(userData.username, style: textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant)),
              ],
            ),
          ),
        ],
      );
    } else {
      content = Row(
        spacing: Spacing.medium,
        children: [
          const CommonShimmer(child: CircleAvatar(radius: 24)),
          Expanded(
            child: Column(
              spacing: Spacing.xSmall,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextShimmer(style: textTheme.titleMedium, width: 160),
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
