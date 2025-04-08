import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'logic/shipment_bloc.dart';
import 'logic/shipment_event.dart';

class ShipmentsShellBuilder extends StatelessWidget {
  const ShipmentsShellBuilder({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return ShipmentsBloc(shipmentRepository: RepositoryProvider.of(context))..add(const ShipmentFetch());
      },
      child: child,
    );
  }
}
