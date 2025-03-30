import 'package:flutter/material.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/presentation.dart';

class FinanceCustomerInvoiceScreen extends StatelessWidget {
  const FinanceCustomerInvoiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(appBar: AppToolbar(leading: MainDrawerButton()));
  }
}
