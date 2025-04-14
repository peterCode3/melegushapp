import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/presentation/helpers/loading_dialog_handler.dart';

import 'logic/groups_bloc.dart';
import 'logic/groups_event.dart';

class GroupsShellBuilder extends StatelessWidget {
  const GroupsShellBuilder({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return UserGroupsBloc(
          userRepository: RepositoryProvider.of(context),
          loadingHandler: LoadingDialogHandler(context: context),
        )..add(const UserGroupsFetch());
      },
      child: PopScope(canPop: false, child: child),
    );
  }
}
