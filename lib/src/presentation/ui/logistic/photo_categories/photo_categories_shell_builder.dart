import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/presentation/helpers/loading_dialog_handler.dart';

import 'logic/photo_categories_bloc.dart';
import 'logic/photo_categories_event.dart';

class LogisticPhotoCategoryShellBuilder extends StatelessWidget {
  const LogisticPhotoCategoryShellBuilder({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return LogisticPhotoCategoriesBloc(
          logisticRepository: RepositoryProvider.of(context),
          loadingHandler: LoadingDialogHandler(context: context),
        )..add(const LogisticPhotoCategoriesFetch());
      },
      child: PopScope(canPop: false, child: child),
    );
  }
}
