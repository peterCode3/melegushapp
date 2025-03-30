import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/logic/main_navigation.dart';

import 'widgets/drawer.dart';

class MainRouteShell extends StatelessWidget {
  const MainRouteShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => MainNavigationBloc(),
      child: BlocSelector<MainNavigationBloc, MainNavigationState, MainNavDestination>(
        selector: (state) => state.destination,
        builder: (context, destination) {
          return PopScope(
            canPop: destination == MainNavDestination.home,
            onPopInvokedWithResult: (didPop, result) {
              if (didPop) return;
              context.read<MainNavigationBloc>().add(const MainNavigationDestinationChanged(MainNavDestination.home));
            },
            child: Scaffold(
              appBar: AppToolbar(
                leading: Builder(
                  builder: (context) {
                    return MenuIconButton(
                      onPressed: () {
                        Scaffold.of(context).openDrawer();
                      },
                    );
                  }
                ),
              ),
              drawer: const MainDrawer(),
              body: child,
            ),
          );
        },
      ),
    );
  }
}
