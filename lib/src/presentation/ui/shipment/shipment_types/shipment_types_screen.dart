import 'package:flutter/material.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/presentation.dart';


class ShipmentTypesScreen extends StatelessWidget {
  const ShipmentTypesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(appBar: AppToolbar(leading: MainDrawerButton()));
  }
}
