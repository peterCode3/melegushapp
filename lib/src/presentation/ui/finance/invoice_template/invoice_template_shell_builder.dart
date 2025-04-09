import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/presentation/helpers/loading_dialog_handler.dart';

import 'logic/finance_invoice_template_bloc.dart';
import 'logic/finance_invoice_template_event.dart';

class FinanceInvoiceTemplateShellBuilder extends StatelessWidget {
  const FinanceInvoiceTemplateShellBuilder({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return FinanceInvoiceTemplateBloc(
          financeRepository: RepositoryProvider.of(context),
          loadingHandler: LoadingDialogHandler(context: context),
        )..add(const FinanceInvoiceTemplateFetch());
      },
      child: child,
    );
  }
}
