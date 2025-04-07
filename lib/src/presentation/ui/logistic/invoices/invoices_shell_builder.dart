import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'logic/invoices_bloc.dart';
import 'logic/invoices_event.dart';

class LogisticInvoicesShellBuilder extends StatelessWidget {
  const LogisticInvoicesShellBuilder({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return LogisticInvoicesBloc(logisticRepository: RepositoryProvider.of(context))
          ..add(const LogisticInvoicesFetch());
      },
      child: child,
    );
  }
}
