import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'logic/photo_categories_bloc.dart';
import 'logic/photo_categories_event.dart';

class LogisticPhotoCategoryShellBuilder extends StatelessWidget {
  const LogisticPhotoCategoryShellBuilder({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return LogisticPhotoCategoriesBloc(logisticRepository: RepositoryProvider.of(context))
          ..add(const LogisticPhotoCategoriesFetch());
      },
      child: child,
    );
  }
}
