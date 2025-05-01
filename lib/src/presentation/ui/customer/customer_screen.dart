import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/presentation/logic/customer_navigation.dart';

import 'bottom_navigation.dart';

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
      CustomerNavDestination.dashboard => const Placeholder(),
      CustomerNavDestination.logistics => const Placeholder(),
      CustomerNavDestination.shipments => const Placeholder(),
      CustomerNavDestination.finance => const Placeholder(),
      CustomerNavDestination.users => const Placeholder(),
    };

    return Scaffold(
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
    );
  }
}
