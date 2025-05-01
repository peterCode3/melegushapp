import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/presentation/helpers/loading_dialog_handler.dart';

import 'logic/vehicle_task_type_bloc.dart';
import 'logic/vehicle_task_type_event.dart';

class ShipmentVehicleTaskTypesShellBuilder extends StatelessWidget {
  const ShipmentVehicleTaskTypesShellBuilder({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return VehicleTaskTypeBloc(
          shipmentRepository: RepositoryProvider.of(context),
          loadingHandler: LoadingDialogHandler(context: context),
        )..add(const VehicleTaskTypeFetch());
      },
      child: NavigatorPopHandler(child: child),
    );
  }
}
