import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'logic/my_invoice_bloc.dart';
import 'logic/my_invoice_event.dart';

class FinanceMyInvoiceShellBuilder extends StatelessWidget {
  const FinanceMyInvoiceShellBuilder({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return FinanceInvoiceBloc(financeRepository: RepositoryProvider.of(context))..add(const FinanceInvoiceFetch());
      },
      child: PopScope(canPop: false, child: child),
    );
  }
}
