import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/presentation/helpers/user_permission_helper.dart';
import 'package:melegush/src/presentation/logic/customer_navigation.dart';
import 'package:melegush/src/presentation/logic/user_profile.dart';
import 'package:melegush/src/presentation/resources/assets.dart';
import 'package:melegush/src/presentation/resources/constraints.dart';
import 'package:ui_components/ui_components.dart';

class BottomNavigation extends StatelessWidget {
  const BottomNavigation({super.key, required this.destination, required this.onChanged});

  final CustomerNavDestination destination;
  final ValueChanged<CustomerNavDestination> onChanged;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final hasPermission = context.select<UserProfileBloc, UserPermissionChecker>((bloc) => bloc.permissionChecker);

    bool hasLogisticPermission =
        hasPermission(UserPermissionConstants.viewLogisticVehicles) ||
        hasPermission(UserPermissionConstants.viewLogisticDestinations) ||
        hasPermission(UserPermissionConstants.viewLogisticDeliveryStatus) ||
        hasPermission(UserPermissionConstants.viewLogisticVehiclePhotoCategory) ||
        hasPermission(UserPermissionConstants.viewLogisticInvoices) ||
        hasPermission(UserPermissionConstants.viewLogisticPricing);

    bool hasShipmentPermission =
        hasPermission(UserPermissionConstants.viewShipment) ||
        hasPermission(UserPermissionConstants.viewShipmentType) ||
        hasPermission(UserPermissionConstants.viewShipmentCompany) ||
        hasPermission(UserPermissionConstants.viewVehicleTaskType);

    bool hasFinancePermission =
        hasPermission(UserPermissionConstants.viewFinanceCustomerInvoices) ||
        hasPermission(UserPermissionConstants.viewFinanceMyInvoices);

    bool hasUserPermission =
        hasPermission(UserPermissionConstants.viewUsers) || hasPermission(UserPermissionConstants.viewGroups);

    final items = [
      _BottomNavItemView(
        icon: MainNavIcons.dashboard,
        label: 'Dashboard',
        selected: destination == CustomerNavDestination.dashboard,
        onPressed: () => onChanged(CustomerNavDestination.dashboard),
      ),

      if (hasLogisticPermission)
        _BottomNavItemView(
          icon: MainNavIcons.logistics,
          label: 'Logistics',
          selected: destination == CustomerNavDestination.logistics,
          onPressed: () => onChanged(CustomerNavDestination.logistics),
        ),

      if (hasShipmentPermission)
        _BottomNavItemView(
          icon: MainNavIcons.shipment,
          label: 'Shipments',
          selected: destination == CustomerNavDestination.shipments,
          onPressed: () => onChanged(CustomerNavDestination.shipments),
        ),

      if (hasFinancePermission)
        _BottomNavItemView(
          icon: MainNavIcons.finance,
          label: 'Finance',
          selected: destination == CustomerNavDestination.finance,
          onPressed: () => onChanged(CustomerNavDestination.finance),
        ),

      if (hasUserPermission)
        _BottomNavItemView(
          icon: MainNavIcons.users,
          label: 'Users',
          selected: destination == CustomerNavDestination.users,
          onPressed: () => onChanged(CustomerNavDestination.users),
        ),
    ];

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLowest,
        border: Border(top: BorderSide(color: colorScheme.outline)),
      ),
      child: SafeArea(
        top: false,
        maintainBottomViewPadding: true,
        minimum: const EdgeInsets.symmetric(horizontal: Spacing.medium),
        child: Center(
          heightFactor: 1.0,
          child: ConstrainedBox(
            constraints: LayoutConstraints.bottomNavigation,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(items.length, (index) {
                return Expanded(child: items[index]);
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomNavItemView extends StatelessWidget {
  const _BottomNavItemView({required this.onPressed, this.selected = false, required this.icon, required this.label});

  final String icon;
  final String label;
  final bool selected;

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final selectedColor = theme.colorScheme.onPrimaryContainer;
    final unselectedColor = theme.colorScheme.onSurfaceVariant;

    return Material(
      type: MaterialType.transparency,
      shape: LinearBorder(
        side: BorderSide(width: 2, color: theme.colorScheme.onPrimaryContainer),
        top: selected ? const LinearBorderEdge(size: 0.8) : null,
      ),
      child: InkWell(
        onTap: onPressed,
        borderRadius: ShapeBorderRadius.medium,
        focusColor: selectedColor.withValues(alpha: 0.05),
        highlightColor: selectedColor.withValues(alpha: 0.05),
        splashColor: selectedColor.withValues(alpha: 0.05),
        hoverColor: selectedColor.withValues(alpha: 0.05),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: Spacing.xSmall, horizontal: Spacing.small),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: Spacing.xSmall,
            children: [
              SvgIcon(icon, color: selected ? selectedColor : unselectedColor),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    style: TextStyle(fontSize: 12, color: selected ? selectedColor : unselectedColor, height: 1.0),
                    softWrap: false,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
