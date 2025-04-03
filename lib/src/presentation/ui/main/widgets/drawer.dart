import 'dart:math' as math;

import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/logic/user_profile.dart';
import 'package:melegush/src/presentation/resources/assets.dart';
import 'package:melegush/src/presentation/ui/main/main_route_shell.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

import 'logout_modal.dart';

class DrawerItem extends Equatable {
  const DrawerItem({required this.icon, required this.title, required this.path, this.items});

  final String icon;
  final String title;
  final String path;
  final List<DrawerSubItem>? items;

  @override
  List<Object?> get props => [title, items];
}

class DrawerSubItem extends Equatable {
  const DrawerSubItem({required this.title, required this.path});

  final String title;
  final String path;

  @override
  List<Object?> get props => [title];
}

class MainDrawer extends StatelessWidget {
  const MainDrawer({super.key});

  Future<void> _showLogoutModal(BuildContext context) async {
    bool? result = await showDialog<bool>(context: context, builder: (context) => const LogoutModal());
    if ((result ?? false) && context.mounted) {
      context.read<UserProfileBloc>().add(const UserLoggedOut());
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final mediaQueryPadding = context.mediaQueryPadding;
    final localizations = context.localizations;
    final margin = AdaptiveLayout.marginOf(context) / 2;
    final spacing = AdaptiveLayout.spacingOf(context);

    final drawerMenu = [
      DrawerItem(icon: MainNavIcons.dashboard, title: localizations.drawerItemDashboard, path: '/'),
      DrawerItem(
        icon: MainNavIcons.logistics,
        title: localizations.drawerItemLogistics,
        path: '/logistic',
        items: [
          DrawerSubItem(title: localizations.drawerSubItemVehicles, path: '/logistic/vehicle'),
          DrawerSubItem(title: localizations.drawerSubItemDestinations, path: '/logistic/destination'),
          DrawerSubItem(title: localizations.drawerSubItemDeliveryStatues, path: '/logistic/delivery-status'),
          DrawerSubItem(title: localizations.drawerSubItemPhotoCategories, path: '/logistic/vehicle-photo-category'),
          DrawerSubItem(title: localizations.drawerSubItemInvoices, path: '/logistic/invoice'),
          DrawerSubItem(title: localizations.drawerSubItemTasks, path: '/logistic/vehicle-task'),
          DrawerSubItem(title: localizations.drawerSubItemMyTasks, path: '/logistic/my-vehicle-task'),
          DrawerSubItem(title: localizations.drawerSubItemCustomerInvoices, path: '/logistic/pricing'),
        ],
      ),
      DrawerItem(
        icon: MainNavIcons.shipment,
        title: localizations.drawerItemShipments,
        path: '/shipment',
        items: [
          DrawerSubItem(title: localizations.drawerSubItemShipments, path: '/shipment/shipment'),
          DrawerSubItem(title: localizations.drawerSubItemShipmentTypes, path: '/shipment/shipment-type'),
          DrawerSubItem(title: localizations.drawerSubItemShipmentCompanies, path: '/shipment/shipment-company'),
          DrawerSubItem(title: localizations.drawerSubItemVehicleTaskTypes, path: '/shipment/vehicle-task-type'),
        ],
      ),
      DrawerItem(
        icon: MainNavIcons.finance,
        title: localizations.drawerItemFinance,
        path: '/finance',
        items: [
          DrawerSubItem(title: localizations.drawerSubItemCustomerInvoices, path: '/finance/customer-invoice'),
          DrawerSubItem(title: localizations.drawerSubItemMyInvoices, path: '/finance/my-invoice'),
        ],
      ),
      DrawerItem(
        icon: MainNavIcons.users,
        title: localizations.drawerItemUsers,
        path: '/user',
        items: [
          DrawerSubItem(title: localizations.drawerSubItemUsers, path: '/user/user'),
          DrawerSubItem(title: localizations.drawerSubItemGroups, path: '/user/group'),
        ],
      ),
      DrawerItem(
        icon: MainNavIcons.profile,
        title: localizations.drawerItemMyProfile,
        path: '/profile',
      ),
      const DrawerItem(
        icon: MainNavIcons.settings,
        title: 'Settings',
        path: '/settings',
      ),
    ];

    return Drawer(
      child: ListTileTheme.merge(
        contentPadding: const EdgeInsetsDirectional.only(start: Spacing.normal, end: Spacing.small),
        shape: Shapes.medium,
        textColor: colorScheme.onSurface,
        iconColor: colorScheme.onSurface,
        selectedTileColor: colorScheme.primaryContainer,
        selectedColor: colorScheme.onPrimaryContainer,
        titleTextStyle: textTheme.labelLarge,
        child: Column(
          children: [
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverGap(mediaQueryPadding.top + spacing),
                  SliverSafeArea(
                    top: false,
                    bottom: false,
                    minimum: EdgeInsets.symmetric(horizontal: margin),
                    sliver: const SliverToBoxAdapter(child: _ProfileCard()),
                  ),
                  SliverSafeArea(
                    top: false,
                    bottom: false,
                    minimum: EdgeInsets.symmetric(horizontal: margin, vertical: spacing),
                    sliver: SliverList.builder(
                      itemCount: drawerMenu.length,
                      itemBuilder: (context, index) => DrawerItemView(item: drawerMenu[index]),
                    ),
                  ),
                ],
              ),
            ),
            SafeArea(
              top: false,
              bottom: false,
              minimum: EdgeInsets.symmetric(horizontal: margin),
              child: const Divider(),
            ),
            SafeArea(
              top: false,
              bottom: false,
              minimum: EdgeInsets.symmetric(horizontal: margin),
              child: _DrawerItemTile(
                onPressed: () => _showLogoutModal(context),
                foregroundColor: colorScheme.error,
                leading: const SvgIcon(MainNavIcons.logout),
                title: const Text('Logout'),
              ),
            ),
            Gap(mediaQueryPadding.bottom + spacing),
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

    UserData? userData = context.select<UserProfileBloc, UserData?>((bloc) => bloc.state.data);

    Widget content;
    if (userData != null) {
      content = Row(
        spacing: Spacing.medium,
        children: [
          NetworkImageBuilder.circle(
            imageUrl: userData.avatar?.file,
            size: 48,
            placeholderBuilder: (context) {
              return const CommonShimmer(child: CircleAvatar(radius: 24));
            },
          ),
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
    this.foregroundColor,
  });

  final VoidCallback onPressed;
  final Widget leading;
  final Widget title;
  final Widget? trailing;
  final bool selected;
  final Color? foregroundColor;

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
        textColor: foregroundColor,
        iconColor: foregroundColor,
        selected: selected,
        leading: leading,
        title: title,
        trailing: trailing,
      ),
    );
  }
}

class DrawerItemView extends StatefulWidget {
  const DrawerItemView({super.key, required this.item});

  final DrawerItem item;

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
      bool selected =
          uri.path == widget.item.path || uri.pathSegments.firstOrNull == widget.item.path.replaceFirst('/', '');
      if (selected != _selected) {
        _selected = selected;
        if (selected && (widget.item.items?.isNotEmpty ?? false)) {
          _expandedNotifier.value = true;
        }
      }
    }
  }

  void _handleTap() {
    if (widget.item.items?.isEmpty ?? true) {
      MainDrawerHandler.of(context).closeDrawer();
      context.go(widget.item.path);
    }
    _expandedNotifier.value = !_expandedNotifier.value;
  }

  @override
  Widget build(BuildContext context) {
    final effectiveSubItems = widget.item.items ?? [];

    if (effectiveSubItems.isEmpty) {
      return _DrawerItemTile(
        onPressed: _handleTap,
        selected: _selected,
        leading: SvgIcon(widget.item.icon),
        title: Text(widget.item.title),
      );
    }

    final headerTile = _DrawerItemTile(
      onPressed: _handleTap,
      selected: _selected,
      leading: SvgIcon(widget.item.icon),
      title: Text(widget.item.title),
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
            child: Column(
              children: List.generate(effectiveSubItems.length, (index) {
                return DrawerSubItemView(subItem: effectiveSubItems[index]);
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class DrawerSubItemView extends StatelessWidget {
  const DrawerSubItemView({super.key, required this.subItem});

  final DrawerSubItem subItem;

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final String? fullPath = GoRouterState.of(context).fullPath;
    bool selected = fullPath != null && Uri.parse(fullPath).path == subItem.path;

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
        context.go(subItem.path);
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
      title: Text(subItem.title),
    );
  }
}
