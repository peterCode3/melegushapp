import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/data/model/logistic/invoice_model.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/components/svg_icon.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/utils.dart';

import 'logic/invoice_detail_cubit.dart';

class ViewInvoiceScreen extends StatelessWidget {
  const ViewInvoiceScreen({super.key, required this.id, this.invoiceData});

  final int id;
  final LogisticInvoiceData? invoiceData;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return InvoiceDetailCubit(id: id, invoiceData: invoiceData, logisticRepository: RepositoryProvider.of(context))
          ..fetch();
      },
      child: const _InvoiceInfoView(),
    );
  }
}

class _InvoiceInfoView extends StatelessWidget {
  const _InvoiceInfoView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppToolbar(
        title: const Text('Invoice Info'),
        actions: [
          IconButton(
            onPressed: () {
              final invoiceID = context.read<InvoiceDetailCubit>().id;
              context.push('/logistic/Task/edit/$invoiceID');
            },
            icon: const SvgIcon(SvgIcons.edit),
          ),
        ],
      ),
      body: const _InvoiceInfoContentView(),
    );
  }
}

class _InvoiceInfoContentView extends StatelessWidget {
  const _InvoiceInfoContentView();

  @override
  Widget build(BuildContext context) {
    final myInvoiceData = context.select<InvoiceDetailCubit, LogisticInvoiceData?>((cubit) => cubit.state.data);
    if (myInvoiceData == null) {
      final loading = context.select<InvoiceDetailCubit, bool>((cubit) => cubit.state.loading);
      return Visibility(visible: loading, child: const LoadingIndicator());
    }

    return SingleChildScrollView(
      child: SafeArea(
        minimum: const EdgeInsets.all(Spacing.medium),
        child: InfoTable(
          children: [
            InfoTableRow(label: const Text('Id'), child: Text(myInvoiceData.id.toString())),
            InfoTableRow(label: const Text('Name'), child: Text(myInvoiceData.name)),
            InfoTableRow(label: const Text('Vehicle Count'), child: Text('${myInvoiceData.count.toString()} pcs.')),
            InfoTableRow(
              label: const Text('Date and Time'),
              child: Text(myInvoiceData.datetime?.toLocalString(AppConstants.localDateTimeFormat) ?? ''),
            ),
          ],
        ),
      ),
    );
  }
}
