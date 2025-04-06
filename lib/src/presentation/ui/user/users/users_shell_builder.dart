import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'logic/users_bloc.dart';
import 'logic/users_event.dart';

class UsersShellBuilder extends StatelessWidget {
  const UsersShellBuilder({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return UsersBloc(userRepository: RepositoryProvider.of(context))
          ..add(const UsersFetch())
          ..add(const UsersFilterFetch());
      },
      child: child,
    );
  }
}
