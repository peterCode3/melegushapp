import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/logic/main_navigation.dart';
import 'package:melegush/src/presentation/logic/user_profile.dart';

import 'widgets/drawer.dart';

class MainRouteShell extends StatelessWidget {
  const MainRouteShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isSuperUser = context.select<UserProfileBloc, bool>((bloc) => bloc.state.data?.isSuperuser ?? false);
    final isStaff = context.select<UserProfileBloc, bool>((bloc) => bloc.state.data?.isStaff ?? false);

    final bool isCustomer = !isSuperUser && !isStaff;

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
            child: MainDrawerHandler(child: child),
          );
        },
      ),
    );
  }
}

class MainDrawerButton extends StatelessWidget {
  const MainDrawerButton({super.key});

  @override
  Widget build(BuildContext context) {
    return MenuIconButton(
      onPressed: () {
        MainDrawerHandler.of(context).openDrawer();
      },
    );
  }
}

class _MainDrawerHandler extends InheritedWidget {
  const _MainDrawerHandler({required super.child, required MainDrawerHandlerState state}) : _state = state;

  final MainDrawerHandlerState _state;

  @override
  bool updateShouldNotify(_MainDrawerHandler old) {
    return _state != old._state;
  }
}

class MainDrawerHandler extends StatefulWidget {
  const MainDrawerHandler({super.key, required this.child});

  final Widget child;

  static MainDrawerHandlerState of(BuildContext context) {
    final _MainDrawerHandler? result = context.dependOnInheritedWidgetOfExactType<_MainDrawerHandler>();
    assert(result != null, 'No _MainDrawerHandler found in context');
    return result!._state;
  }

  @override
  State<MainDrawerHandler> createState() => MainDrawerHandlerState();
}

class MainDrawerHandlerState extends State<MainDrawerHandler> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();

  bool get isDrawerOpen => _scaffoldKey.currentState?.isDrawerOpen ?? false;

  void openDrawer() {
    _scaffoldKey.currentState?.openDrawer();
  }

  void closeDrawer() {
    _scaffoldKey.currentState?.closeDrawer();
  }

  @override
  Widget build(BuildContext context) {
    return _MainDrawerHandler(
      state: this,
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        drawerEnableOpenDragGesture: false,
        key: _scaffoldKey,
        drawer: const MainDrawer(),
        body: widget.child,
      ),
    );
  }
}
