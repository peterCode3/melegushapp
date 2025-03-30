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

  @override
  Widget build(BuildContext context) {
    final mediaQueryPadding = context.mediaQueryPadding;
    final localizations = context.localizations;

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
      DrawerItem(icon: MainNavIcons.profile, title: localizations.drawerItemMyProfile, path: '/profile'),
    ];

    return Drawer(
      child: CustomScrollView(
        slivers: [
          SliverGap(mediaQueryPadding.top + Spacing.normal),
          const SliverSafeAreaDirectional(
            top: false,
            bottom: false,
            minimum: EdgeInsets.symmetric(horizontal: Spacing.medium),
            sliver: SliverToBoxAdapter(child: _ProfileCard()),
          ),
          const SliverGap(Spacing.normal),
          SliverSafeAreaDirectional(
            top: false,
            bottom: false,
            minimum: const EdgeInsets.symmetric(horizontal: Spacing.medium),
            sliver: SliverList.builder(
              itemCount: drawerMenu.length,
              itemBuilder: (context, index) => DrawerItemView(item: drawerMenu[index]),
            ),
          ),
          SliverGap(mediaQueryPadding.bottom + Spacing.normal),
        ],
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
          Expanded(child: Text(userData.fullName, style: textTheme.titleMedium)),
        ],
      );
    } else {
      content = Row(
        spacing: Spacing.medium,
        children: [
          const CommonShimmer(child: CircleAvatar(radius: 24)),
          Expanded(child: TextShimmer(style: textTheme.titleMedium)),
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

class DrawerItemView extends StatefulWidget {
  const DrawerItemView({super.key, required this.item});

  final DrawerItem item;

  @override
  State<DrawerItemView> createState() => _DrawerItemViewState();
}

class _DrawerItemViewState extends State<DrawerItemView> {
  late ValueNotifier<bool> _selectedNotifier;
  late ValueNotifier<bool> _expandedNotifier;

  @override
  void initState() {
    super.initState();
    _selectedNotifier = ValueNotifier(false);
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
      if (selected != _selectedNotifier.value) {
        _selectedNotifier.value = selected;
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
    final ThemeData(:colorScheme, :textTheme) = context.theme;

    final effectiveSubItems = widget.item.items ?? [];
    Widget? trailing;

    if (effectiveSubItems.isNotEmpty) {
      trailing = ValueListenableBuilder(
        valueListenable: _expandedNotifier,
        builder: (context, expanded, child) {
          return TweenAnimationBuilder(
            duration: Durations.medium2,
            tween: Tween(begin: 0.0, end: expanded ? 1.0 : 0.0),
            builder: (context, value, child) {
              return Transform.rotate(angle: math.pi / 2 * value, child: child!);
            },
            child: child,
          );
        },
        child: const Icon(Icons.chevron_right),
      );
    }

    final headerTile = ValueListenableBuilder(
      valueListenable: _selectedNotifier,
      builder: (context, selected, child) {
        return ListTile(
          onTap: _handleTap,
          contentPadding: const EdgeInsetsDirectional.only(start: Spacing.medium, end: Spacing.small),
          splashColor: colorScheme.primary.withValues(alpha: 0.1),
          hoverColor: colorScheme.primary.withValues(alpha: 0.1),
          focusColor: colorScheme.primary.withValues(alpha: 0.1),
          titleTextStyle: textTheme.labelLarge,
          shape: Shapes.medium,
          selected: selected,
          iconColor: colorScheme.onSurface,
          selectedTileColor: colorScheme.primaryContainer,
          horizontalTitleGap: Spacing.medium,
          selectedColor: colorScheme.onPrimaryContainer,
          minVerticalPadding: 0,
          visualDensity: VisualDensity.comfortable,
          leading: SvgIcon(widget.item.icon),
          title: Text(widget.item.title),
          trailing: trailing,
        );
      },
    );

    Widget child;
    if (effectiveSubItems.isEmpty) {
      child = headerTile;
    } else {
      child = Column(
        children: [
          headerTile,
          ValueListenableBuilder(
            valueListenable: _expandedNotifier,
            builder: (context, expanded, child) {
              return TweenAnimationBuilder(
                duration: Durations.medium2,
                tween: Tween(begin: 0.0, end: expanded ? 1.0 : 0.0),
                builder: (context, value, child) {
                  return ClipPath(child: Align(heightFactor: value, alignment: Alignment.topCenter, child: child));
                },
                child: child,
              );
            },
            child: ListTileTheme.merge(
              titleTextStyle: textTheme.labelLarge,
              textColor: colorScheme.onSurfaceVariant,
              selectedTileColor: Colors.transparent,
              selectedColor: colorScheme.primary,
              visualDensity: VisualDensity.compact,
              shape: Shapes.small,
              contentPadding: const EdgeInsetsDirectional.only(start: Spacing.large, end: Spacing.small),
              child: Column(
                children: List.generate(effectiveSubItems.length, (index) {
                  return DrawerSubItemView(subItem: effectiveSubItems[index]);
                }),
              ),
            ),
          ),
        ],
      );
    }

    return Material(type: MaterialType.transparency, child: child);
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
      onTap: () {
        MainDrawerHandler.of(context).closeDrawer();
        context.go(subItem.path);
      },
      splashColor: colorScheme.primary.withValues(alpha: 0.1),
      hoverColor: colorScheme.primary.withValues(alpha: 0.1),
      focusColor: colorScheme.primary.withValues(alpha: 0.1),
      selected: selected,
      leading: SizedBox.square(
        dimension: 24,
        child: Center(
          child: CircleAvatar(
            radius: selected ? 4 : 2,
            backgroundColor: selected ? colorScheme.primary : colorScheme.onSurfaceVariant,
          ),
        ),
      ),
      title: Text(subItem.title),
    );
  }
}
