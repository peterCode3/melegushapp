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

    final items = [
      _BottomNavItemView(
        icon: CustomerNavIcons.dashboard,
        label: 'Dashboard',
        selected: destination == CustomerNavDestination.dashboard,
        onPressed: () => onChanged(CustomerNavDestination.dashboard),
      ),

      if (hasPermission(UserPermissionConstants.viewLogisticVehicles))
        _BottomNavItemView(
          icon: CustomerNavIcons.vehicles,
          label: 'Logistics',
          selected: destination == CustomerNavDestination.vehicles,
          onPressed: () => onChanged(CustomerNavDestination.vehicles),
        ),

      if (hasPermission(UserPermissionConstants.viewShipment))
        _BottomNavItemView(
          icon: CustomerNavIcons.shipments,
          label: 'Shipments',
          selected: destination == CustomerNavDestination.shipments,
          onPressed: () => onChanged(CustomerNavDestination.shipments),
        ),

      if (hasPermission(UserPermissionConstants.viewFinanceMyInvoices))
        _BottomNavItemView(
          icon: CustomerNavIcons.finance,
          label: 'Finance',
          selected: destination == CustomerNavDestination.finance,
          onPressed: () => onChanged(CustomerNavDestination.finance),
        ),

      _BottomNavItemView(
        icon: CustomerNavIcons.profile,
        label: 'Profile',
        selected: destination == CustomerNavDestination.profile,
        onPressed: () => onChanged(CustomerNavDestination.profile),
      ),
    ];

    return SafeArea(
      top: false,
      maintainBottomViewPadding: true,
      minimum: const EdgeInsets.symmetric(horizontal: Spacing.normal),
      child: Center(
        heightFactor: 1.0,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: Spacing.small),
          child: ConstrainedBox(
            constraints: LayoutConstraints.bottomNavigation,
            child: Material(
              color: colorScheme.primary,
              shape: const StadiumBorder(),
              child: Padding(
                padding: const EdgeInsets.all(Spacing.xSmall),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(items.length, (index) {
                    return Flexible(child: items[index]);
                  }),
                ),
              ),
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

    return IconButton(
      style: IconButton.styleFrom(
          backgroundColor: selected ? theme.colorScheme.inversePrimary : Colors.transparent,
          foregroundColor: selected ? theme.colorScheme.primary : theme.colorScheme.onPrimary,
          shape: const StadiumBorder(),
          fixedSize: const Size(64, 48)
      ),
      onPressed: onPressed,
      tooltip: label,
      icon: SvgIcon(icon),
    );
  }
}
