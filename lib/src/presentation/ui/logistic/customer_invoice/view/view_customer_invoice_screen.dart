import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/data/model/logistic/customer_invoice_model.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/components/svg_icon.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/utils.dart';

import 'logic/customer_invoice_detail_cubit.dart';

class ViewCustomerInvoiceScreen extends StatelessWidget {
  const ViewCustomerInvoiceScreen({super.key, required this.id, this.customerInvoiceData});

  final int id;
  final LogisticCustomerInvoiceData? customerInvoiceData;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return CustomerInvoiceDetailCubit(
          id: id,
          customerInvoiceData: customerInvoiceData,
          logisticRepository: RepositoryProvider.of(context),
        )..fetch();
      },
      child: const _CustomerInvoiceInfoView(),
    );
  }
}

class _CustomerInvoiceInfoView extends StatelessWidget {
  const _CustomerInvoiceInfoView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppToolbar(
        title: const Text('Customer Invoice Info'),
        actions: [
          IconButton(
            onPressed: () {
              final taskID = context.read<CustomerInvoiceDetailCubit>().id;
              context.push('/logistic/Task/edit/$taskID');
            },
            icon: const SvgIcon(SvgIcons.edit),
          ),
        ],
      ),
      body: const _CustomerInvoiceInfoContentView(),
    );
  }
}

class _CustomerInvoiceInfoContentView extends StatelessWidget {
  const _CustomerInvoiceInfoContentView();

  @override
  Widget build(BuildContext context) {
    final languageCode = context.locale.languageCode;
    final customerInvoiceData = context.select<CustomerInvoiceDetailCubit, LogisticCustomerInvoiceData?>(
      (cubit) => cubit.state.data,
    );
    if (customerInvoiceData == null) {
      final loading = context.select<CustomerInvoiceDetailCubit, bool>((cubit) => cubit.state.loading);
      return Visibility(visible: loading, child: const LoadingIndicator());
    }

    return SingleChildScrollView(
      child: SafeArea(
        minimum: const EdgeInsets.all(Spacing.medium),
        child: InfoTable(
          children: [
            InfoTableRow(label: const Text('Id'), child: Text(customerInvoiceData.id.toString())),
            InfoTableRow(label: const Text('Type'), child: Text(customerInvoiceData.type?.name ?? '')),
            InfoTableRow(
              label: const Text('Date'),
              child: Text(customerInvoiceData.date?.toLocalString(AppConstants.localDateFormat) ?? ''),
            ),
          ],
        ),
      ),
    );
  }
}
