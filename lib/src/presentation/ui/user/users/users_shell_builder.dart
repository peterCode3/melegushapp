import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/presentation/helpers/loading_dialog_handler.dart';

import 'logic/users_bloc.dart';
import 'logic/users_event.dart';

class UsersShellBuilder extends StatelessWidget {
  const UsersShellBuilder({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return UsersBloc(
            userRepository: RepositoryProvider.of(context),
            loadingHandler: LoadingDialogHandler(context: context),
          )
          ..add(const UsersFetch())
          ..add(const UsersFetchFilter());
      },
      child: PopScope(canPop: false, child: child),
    );
  }
}
