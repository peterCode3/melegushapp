import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/presentation/helpers/loading_dialog_handler.dart';

import 'logic/vehicles_bloc.dart';
import 'logic/vehicles_event.dart';

class LogisticVehiclesShellBuilder extends StatelessWidget {
  const LogisticVehiclesShellBuilder({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return LogisticVehiclesBloc(
            logisticRepository: RepositoryProvider.of(context),
            loadingHandler: LoadingDialogHandler(context: context),
          )
          ..add(const LogisticVehiclesFetch())
          ..add(const LogisticVehiclesFetchFilter());
      },
      child: PopScope(canPop: false, child: child),
    );
  }
}
