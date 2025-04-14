import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/presentation/helpers/loading_dialog_handler.dart';

import 'logic/delivery_statuses_bloc.dart';
import 'logic/delivery_statuses_event.dart';

class LogisticDeliveryStatusShellBuilder extends StatelessWidget {
  const LogisticDeliveryStatusShellBuilder({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return LogisticDeliveryStatusBloc(
          logisticRepository: RepositoryProvider.of(context),
          loadingHandler: LoadingDialogHandler(context: context),
        )..add(const LogisticDeliveryStatusFetch());
      },
      child: PopScope(canPop: false, child: child),
    );
  }
}
