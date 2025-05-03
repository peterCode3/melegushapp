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

class CustomerFinanceView extends StatelessWidget {
  const CustomerFinanceView({super.key});

  @override
  Widget build(BuildContext context) {
    final mediaQueryPadding = context.mediaQueryPadding;

    final hasPermission = context.select<UserProfileBloc, UserPermissionChecker>((bloc) => bloc.permissionChecker);

    print(hasPermission(UserPermissionConstants.viewFinanceCustomerInvoices));

    final menuItems = [
      if (hasPermission(UserPermissionConstants.viewFinanceCustomerInvoices))
        GridMenuTile(
          title: const Text('Customer Invoices'),
          onPressed: () => context.go('/customer/finance/customer-invoice'),
        ),

      if (hasPermission(UserPermissionConstants.viewFinanceMyInvoices))
        GridMenuTile(title: const Text('My Invoices'), onPressed: () => context.go('/customer/finance/my-invoice')),
    ];

    return Scaffold(
      appBar: const AppToolbar(title: Text('Finance'), actions: [ProfileMenuButton()]),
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
