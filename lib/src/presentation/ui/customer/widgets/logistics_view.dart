import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/helpers/user_permission_helper.dart';
import 'package:melegush/src/presentation/logic/user_profile.dart';
import 'package:melegush/src/utils/utils.dart';

import 'profile_menu.dart';

class CustomerLogisticsView extends StatelessWidget {
  const CustomerLogisticsView({super.key});

  @override
  Widget build(BuildContext context) {
    final mediaQueryPadding = context.mediaQueryPadding;

    final hasPermission = context.select<UserProfileBloc, UserPermissionChecker>((bloc) => bloc.permissionChecker);

    final menuItems = [
      if (hasPermission(UserPermissionConstants.viewLogisticVehicles))
        GridMenuTile(title: const Text('Vehicles'), onPressed: () => context.go('/customer/logistic/vehicle')),
      if (hasPermission(UserPermissionConstants.viewLogisticDestinations))
        GridMenuTile(title: const Text('Destinations'), onPressed: () => context.go('/customer/logistic/destination')),
      if (hasPermission(UserPermissionConstants.viewLogisticDeliveryStatus))
        GridMenuTile(
          title: const Text('Delivery Statues'),
          onPressed: () => context.go('/customer/logistic/delivery-status'),
        ),
      if (hasPermission(UserPermissionConstants.viewLogisticVehiclePhotoCategory))
        GridMenuTile(
          title: const Text('Photo Categories'),
          onPressed: () => context.go('/customer/logistic/vehicle-photo-category'),
        ),
      if (hasPermission(UserPermissionConstants.viewLogisticInvoices))
        GridMenuTile(title: const Text('Invoices'), onPressed: () => context.go('/customer/logistic/invoice')),
      if (hasPermission(UserPermissionConstants.viewLogisticPricing))
        GridMenuTile(title: const Text('Customer Invoices'), onPressed: () => context.go('/customer/logistic/pricing')),
    ];

    return Scaffold(
      appBar: const AppToolbar(title: Text('Logistics'), actions: [ProfileMenuButton()]),
      body: CustomScrollView(
        slivers: [
          const SliverGap(Spacing.medium),
          SliverSafeArea(
            top: false,
            bottom: false,
            minimum: const EdgeInsets.symmetric(horizontal: Spacing.medium),
            sliver: SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 200,
                childAspectRatio: 1.5,
                crossAxisSpacing: Spacing.medium,
                mainAxisSpacing: Spacing.medium,
              ),
              itemCount: menuItems.length,
              itemBuilder: (context, index) {
                return menuItems[index];
              },
            ),
          ),
          SliverGap(mediaQueryPadding.bottom + Spacing.medium),
        ],
      ),
    );
  }
}
