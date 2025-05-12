import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/utils/utils.dart';

class CustomerFinanceView extends StatelessWidget {
  const CustomerFinanceView({super.key});

  @override
  Widget build(BuildContext context) {
    final mediaQueryPadding = context.mediaQueryPadding;

    final menuItems = [
      GridMenuTile(title: const Text('Paid'), onPressed: () => context.go('/customer/finance/invoices/paid')),
      GridMenuTile(
        title: const Text('Partially Paid'),
        onPressed: () => context.go('/customer/invoices/partially-paid'),
      ),
      GridMenuTile(title: const Text('Unpaid'), onPressed: () => context.go('/customer/finance/invoices/unpaid')),
    ];

    return Scaffold(
      appBar: const AppToolbar(title: Text('Finance')),
      body: CustomScrollView(
        slivers: [
          const SliverGap(Spacing.medium),
          SliverSafeArea(
            top: false,
            bottom: false,
            minimum: const EdgeInsets.symmetric(horizontal: Spacing.normal),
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
