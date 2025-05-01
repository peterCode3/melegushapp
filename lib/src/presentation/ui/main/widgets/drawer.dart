import 'dart:math' as math;

import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/helpers/user_permission_helper.dart';
import 'package:melegush/src/presentation/logic/user_profile.dart';
import 'package:melegush/src/presentation/resources/assets.dart';
import 'package:melegush/src/presentation/ui/main/main_route_shell.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

import '../../profile/widgets/logout_sheet.dart';

class MainDrawer extends StatelessWidget {
  const MainDrawer({super.key});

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
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final localizations = context.localizations;
    final margin = AdaptiveLayout.marginOf(context) / 2;

    final mediaQuerySize = context.mediaQuerySize;
    final mediaQueryPadding = context.mediaQueryPadding;
    final drawerWidth = (mediaQuerySize.width * 0.8).clamp(240.0, 360.0);

    final hasPermission = context.select<UserProfileBloc, UserPermissionChecker>((bloc) => bloc.permissionChecker);

    final logisticOptions = <Widget>[
      if (hasPermission(UserPermissionConstants.viewLogisticVehicles))
        DrawerSubItemView(title: localizations.drawerSubItemVehicles, path: '/logistic/vehicle'),
      if (hasPermission(UserPermissionConstants.viewLogisticDestinations))
        DrawerSubItemView(title: localizations.drawerSubItemDestinations, path: '/logistic/destination'),
      if (hasPermission(UserPermissionConstants.viewLogisticDeliveryStatus))
        DrawerSubItemView(title: localizations.drawerSubItemDeliveryStatues, path: '/logistic/delivery-status'),
      if (hasPermission(UserPermissionConstants.viewLogisticVehiclePhotoCategory))
        DrawerSubItemView(title: localizations.drawerSubItemPhotoCategories, path: '/logistic/vehicle-photo-category'),
      if (hasPermission(UserPermissionConstants.viewLogisticInvoices))
        DrawerSubItemView(title: localizations.drawerSubItemInvoices, path: '/logistic/invoice'),
      /*
      TODO: Implement it whenever it is ready
      DrawerSubItemView(title: localizations.drawerSubItemTasks, path: '/logistic/vehicle-task'),
      DrawerSubItemView(
        title: localizations.drawerSubItemMyTasks,
        path: '/logistic/my-vehicle-task',
      ),
      */
      if (hasPermission(UserPermissionConstants.viewLogisticPricing))
        DrawerSubItemView(title: localizations.drawerSubItemCustomerInvoices, path: '/logistic/pricing'),
    ];

    final shipmentOptions = <Widget>[
      if (hasPermission(UserPermissionConstants.viewShipment))
        DrawerSubItemView(title: localizations.drawerSubItemShipments, path: '/shipment/shipment'),
      if (hasPermission(UserPermissionConstants.viewShipmentType))
        DrawerSubItemView(title: localizations.drawerSubItemShipmentTypes, path: '/shipment/shipment-type'),
      if (hasPermission(UserPermissionConstants.viewShipmentCompany))
        DrawerSubItemView(title: localizations.drawerSubItemShipmentCompanies, path: '/shipment/shipment-company'),
      if (hasPermission(UserPermissionConstants.viewVehicleTaskType))
        DrawerSubItemView(title: localizations.drawerSubItemVehicleTaskTypes, path: '/shipment/vehicle-task-type'),
    ];

    final financeOptions = <Widget>[
      if (hasPermission(UserPermissionConstants.viewFinanceCustomerInvoices))
        DrawerSubItemView(title: localizations.drawerSubItemCustomerInvoices, path: '/finance/customer-invoice'),
      if (hasPermission(UserPermissionConstants.viewFinanceMyInvoices))
        DrawerSubItemView(title: localizations.drawerSubItemMyInvoices, path: '/finance/my-invoice'),
    ];

    final userOptions = <Widget>[
      if (hasPermission(UserPermissionConstants.viewUsers))
        DrawerSubItemView(title: localizations.drawerSubItemUsers, path: '/user/user'),
      if (hasPermission(UserPermissionConstants.viewGroups))
        DrawerSubItemView(title: localizations.drawerSubItemGroups, path: '/user/group'),
    ];

    return Drawer(
      width: drawerWidth,
      child: ListTileTheme.merge(
        contentPadding: const EdgeInsetsDirectional.only(start: Spacing.normal, end: Spacing.small),
        shape: Shapes.medium,
        textColor: colorScheme.onSurface,
        iconColor: colorScheme.onSurface,
        selectedTileColor: colorScheme.primaryContainer,
        selectedColor: colorScheme.onPrimaryContainer,
        titleTextStyle: textTheme.labelLarge,
        child: Column(
          spacing: Spacing.small,
          children: [
            SafeArea(
              bottom: false,
              minimum: EdgeInsets.symmetric(horizontal: margin),
              child: const Padding(padding: EdgeInsets.only(top: Spacing.normal), child: _ProfileCard()),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: Spacing.small),
                child: SafeArea(
                  top: false,
                  bottom: false,
                  minimum: EdgeInsets.symmetric(horizontal: margin),
                  child: Column(
                    children: [
                      DrawerItemView(icon: MainNavIcons.dashboard, title: localizations.drawerItemDashboard, path: '/'),
                      if (logisticOptions.isNotEmpty)
                        DrawerItemView(
                          icon: MainNavIcons.logistics,
                          title: localizations.drawerItemLogistics,
                          path: '/logistic',
                          children: logisticOptions,
                        ),
                      if (shipmentOptions.isNotEmpty)
                        DrawerItemView(
                          icon: MainNavIcons.shipment,
                          title: localizations.drawerItemShipments,
                          path: '/shipment',
                          children: shipmentOptions,
                        ),
                      if (financeOptions.isNotEmpty)
                        DrawerItemView(
                          icon: MainNavIcons.finance,
                          title: localizations.drawerItemFinance,
                          path: '/finance',
                          children: financeOptions,
                        ),
                      if (userOptions.isNotEmpty)
                        DrawerItemView(
                          icon: MainNavIcons.users,
                          title: localizations.drawerItemUsers,
                          path: '/user',
                          children: userOptions,
                        ),
                      if (hasPermission(UserPermissionConstants.updateProfile))
                        DrawerItemView(
                          icon: MainNavIcons.profile,
                          title: localizations.drawerItemMyProfile,
                          path: '/profile',
                        ),
                      const DrawerItemView(icon: MainNavIcons.settings, title: 'Settings', path: '/settings'),
                    ],
                  ),
                ),
              ),
            ),
            const Divider(indent: Spacing.small, endIndent: Spacing.small),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: margin),
              child: ListTile(
                onTap: () => _showLogoutSheet(context),
                splashColor: colorScheme.error.withValues(alpha: 0.1),
                hoverColor: colorScheme.error.withValues(alpha: 0.1),
                focusColor: colorScheme.error.withValues(alpha: 0.1),
                textColor: colorScheme.error,
                iconColor: colorScheme.error,
                leading: const SvgIcon(MainNavIcons.logout),
                title: const Text('Logout'),
              ),
            ),
            Gap(mediaQueryPadding.bottom),
          ],
        ),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard();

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

class _DrawerItemTile extends StatelessWidget {
  const _DrawerItemTile({
    required this.onPressed,
    required this.leading,
    required this.title,
    this.trailing,
    this.selected = false,
  });

  final VoidCallback onPressed;
  final Widget leading;
  final Widget title;
  final Widget? trailing;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme) = context.theme;

    return Material(
      type: MaterialType.transparency,
      child: ListTile(
        onTap: onPressed,
        splashColor: colorScheme.primary.withValues(alpha: 0.1),
        hoverColor: colorScheme.primary.withValues(alpha: 0.1),
        focusColor: colorScheme.primary.withValues(alpha: 0.1),
        selected: selected,
        leading: leading,
        title: title,
        trailing: trailing,
      ),
    );
  }
}

class DrawerItemView extends StatefulWidget {
  const DrawerItemView({super.key, required this.icon, required this.title, required this.path, this.children});

  final String icon;
  final String title;
  final String path;
  final List<Widget>? children;

  @override
  State<DrawerItemView> createState() => _DrawerItemViewState();
}

class _DrawerItemViewState extends State<DrawerItemView> {
  bool _selected = false;
  late ValueNotifier<bool> _expandedNotifier;

  @override
  void initState() {
    super.initState();
    _expandedNotifier = ValueNotifier(false);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final String? fullPath = GoRouterState.of(context).fullPath;
    if (fullPath != null) {
      final uri = Uri.parse(fullPath);
      bool selected = uri.path == widget.path || uri.pathSegments.firstOrNull == widget.path.replaceFirst('/', '');
      if (selected != _selected) {
        _selected = selected;
        if (selected && (widget.children?.isNotEmpty ?? false)) {
          _expandedNotifier.value = true;
        }
      }
    }
  }

  void _handleTap() {
    if (widget.children?.isEmpty ?? true) {
      MainDrawerHandler.of(context).closeDrawer();
      context.go(widget.path);
    }
    _expandedNotifier.value = !_expandedNotifier.value;
  }

  @override
  Widget build(BuildContext context) {
    final effectiveSubItems = widget.children ?? [];

    if (effectiveSubItems.isEmpty) {
      return _DrawerItemTile(
        onPressed: _handleTap,
        selected: _selected,
        leading: SvgIcon(widget.icon),
        title: Text(widget.title),
      );
    }

    final headerTile = _DrawerItemTile(
      onPressed: _handleTap,
      selected: _selected,
      leading: SvgIcon(widget.icon),
      title: Text(widget.title),
      trailing: ValueListenableBuilder(
        valueListenable: _expandedNotifier,
        builder: (context, expanded, child) {
          return TweenAnimationBuilder(
            duration: Durations.medium2,
            tween: Tween(end: expanded ? 1.0 : 0.0),
            builder: (context, value, child) {
              return Transform.rotate(angle: math.pi / 2 * value, child: child!);
            },
            child: child,
          );
        },
        child: const Icon(Icons.chevron_right_rounded),
      ),
    );

    return Material(
      type: MaterialType.transparency,
      child: Column(
        children: [
          headerTile,
          ValueListenableBuilder(
            valueListenable: _expandedNotifier,
            builder: (context, expanded, child) {
              return TweenAnimationBuilder(
                duration: Durations.medium2,
                tween: Tween(end: expanded ? 1.0 : 0.0),
                builder: (context, value, child) {
                  return ClipPath(child: Align(heightFactor: value, alignment: Alignment.topCenter, child: child));
                },
                child: child,
              );
            },
            child: Column(children: effectiveSubItems),
          ),
        ],
      ),
    );
  }
}

class DrawerSubItemView extends StatelessWidget {
  const DrawerSubItemView({super.key, required this.title, required this.path});

  final String title;
  final String path;

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final String? fullPath = GoRouterState.of(context).fullPath;
    bool selected = fullPath != null && Uri.parse(fullPath).path == path;

    return ListTile(
      splashColor: colorScheme.primary.withValues(alpha: 0.1),
      hoverColor: colorScheme.primary.withValues(alpha: 0.1),
      focusColor: colorScheme.primary.withValues(alpha: 0.1),
      iconColor: colorScheme.onSurfaceVariant,
      textColor: colorScheme.onSurfaceVariant,
      selectedTileColor: Colors.transparent,
      selectedColor: colorScheme.primary,
      minTileHeight: 48,
      shape: Shapes.small,
      onTap: () {
        MainDrawerHandler.of(context).closeDrawer();
        context.go(path);
      },
      selected: selected,
      leading: SizedBox.square(
        dimension: 24,
        child: Center(
          child: Builder(
            builder: (context) {
              final foregroundColor = IconTheme.of(context).color;
              return CircleAvatar(radius: selected ? 4 : 2, backgroundColor: foregroundColor);
            },
          ),
        ),
      ),
      title: Text(title),
    );
  }
}
