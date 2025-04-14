import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/presentation/helpers/loading_dialog_handler.dart';
import 'logic/destination_bloc.dart';
import 'logic/destination_event.dart';

class LogisticDestinationsShellBuilder extends StatelessWidget {
  const LogisticDestinationsShellBuilder({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return LogisticDestinationBloc(
          logisticRepository: RepositoryProvider.of(context),
          loadingHandler: LoadingDialogHandler(context: context),
        )..add(const LogisticDestinationFetch());
      },
      child: PopScope(canPop: false, child: child),
    );
  }
}
