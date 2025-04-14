import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/presentation/helpers/loading_dialog_handler.dart';

import 'logic/customer_invoice_bloc.dart';
import 'logic/customer_invoice_event.dart';

class FinanceCustomerInvoiceShellBuilder extends StatelessWidget {
  const FinanceCustomerInvoiceShellBuilder({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return FinanceCustomerInvoiceBloc(
            financeRepository: RepositoryProvider.of(context),
            loadingHandler: LoadingDialogHandler(context: context),
          )
          ..add(const FinanceCustomerInvoiceFetch())
          ..add(const FinanceCustomerInvoiceFetchFilter());
      },
      child: PopScope(canPop: false, child: child),
    );
  }
}
