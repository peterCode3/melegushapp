import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/presentation/helpers/loading_dialog_handler.dart';

import 'logic/shipment_type_bloc.dart';
import 'logic/shipment_type_event.dart';

class ShipmentTypesShellBuilder extends StatelessWidget {
  const ShipmentTypesShellBuilder({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return ShipmentTypeBloc(
          shipmentRepository: RepositoryProvider.of(context),
          loadingHandler: LoadingDialogHandler(context: context),
        )..add(const ShipmentTypeFetch());
      },
      child: PopScope(canPop: false, child: child),
    );
  }
}
