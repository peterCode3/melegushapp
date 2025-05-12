import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/presentation/logic/customer_navigation.dart';

import 'finance/finance_view.dart';
import 'logistics/logistics_view.dart';
import 'profile/profile_view.dart';
import 'shipments/shipments_view.dart';
import 'widgets/bottom_navigation.dart';
import 'widgets/dashboard_view.dart';

class CustomerScreen extends StatelessWidget {
  const CustomerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (context) => CustomerNavigationBloc(), child: const _CustomerView());
  }
}

class _CustomerView extends StatelessWidget {
  const _CustomerView();

  @override
  Widget build(BuildContext context) {
    final selectedDestination = context.select<CustomerNavigationBloc, CustomerNavDestination>(
      (value) => value.state.destination,
    );

    final content = switch (selectedDestination) {
      CustomerNavDestination.dashboard => const CustomerDashboardView(),
      CustomerNavDestination.vehicles => const CustomerLogisticsView(),
      CustomerNavDestination.shipments => const CustomerShipmentsView(),
      CustomerNavDestination.finance => const CustomerFinanceView(),
      CustomerNavDestination.profile => const CustomerProfileView(),
    };

    return PopScope(
      canPop: selectedDestination == CustomerNavDestination.dashboard,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        context.read<CustomerNavigationBloc>().add(
          const CustomerNavigationDestinationChanged(CustomerNavDestination.dashboard),
        );
      },
      child: Scaffold(
        extendBodyBehindAppBar: true,
        extendBody: true,
        body: PageTransitionSwitcher(
          transitionBuilder: (child, primaryAnimation, secondaryAnimation) {
            return SharedAxisTransition(
              animation: primaryAnimation,
              secondaryAnimation: secondaryAnimation,
              transitionType: SharedAxisTransitionType.vertical,
              fillColor: Colors.transparent,
              child: child,
            );
          },
          child: content,
        ),
        bottomNavigationBar: BottomNavigation(
          destination: selectedDestination,
          onChanged: (destination) {
            HapticFeedback.mediumImpact();
            context.read<CustomerNavigationBloc>().add(CustomerNavigationDestinationChanged(destination));
          },
        ),
      ),
    );
  }
}
