import 'package:flutter/material.dart';
import 'package:melegush/src/presentation/components/components.dart';

import 'widgets/drawer.dart';

class MainRouteShell extends StatelessWidget {
  const MainRouteShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MainDrawerHandler(child: child);
  }
}

class MainDrawerButton extends StatelessWidget {
  const MainDrawerButton({super.key, this.color});

  final Color? color;

  @override
  Widget build(BuildContext context) {
    return MenuIconButton(
      color: color,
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
