import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/data/model/logistic/invoice_model.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/presentation.dart';
import 'package:melegush/src/utils/constants.dart';
import 'package:melegush/src/utils/extensions/build_context_extensions.dart';
import 'package:melegush/src/utils/extensions/date_time_extensions.dart';

import 'logic/invoices_bloc.dart';
import 'logic/invoices_event.dart';

class LogisticInvoicesScreen extends StatelessWidget {
  const LogisticInvoicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return LogisticInvoicesBloc(logisticRepository: RepositoryProvider.of(context))
          ..add(const LogisticInvoicesFetch());
      },
      child: const _LogisticInvoicesView(),
    );
  }
}

class _LogisticInvoicesView extends StatelessWidget {
  const _LogisticInvoicesView();

  @override
  Widget build(BuildContext context) {
    final hasMetadata = context.select<LogisticInvoicesBloc, bool>((bloc) => bloc.state.metadata.totalPages > 0);

    return Scaffold(
      appBar: const AppToolbar(leading: MainDrawerButton()),
      body: const _LogisticInvoicesContentView(),
      bottomNavigationBar: hasMetadata ? const _BottomBar() : null,
    );
  }
}

class _LogisticInvoicesContentView extends StatelessWidget {
  const _LogisticInvoicesContentView();

  @override
  Widget build(BuildContext context) {
    final data = context.select<LogisticInvoicesBloc, List<LogisticInvoiceData>>((bloc) => bloc.state.data);
    final loading = context.select<LogisticInvoicesBloc, bool>((bloc) => bloc.state.loading);

    return SafeArea(
      minimum: const EdgeInsets.all(Spacing.small),
      child: PaginationDataTable(
        columns: [
          const PaginationDataColumn(label: 'Id'),
          const PaginationDataColumn(label: 'Name'),
          const PaginationDataColumn(label: 'Vehicle Count'),
          const PaginationDataColumn(label: 'Date And Time'),
          const PaginationDataColumn(label: 'Actions'),
        ],
        rows: List.generate(data.length, (index) {
          return PaginationDataRow(
            children: [
              PaginationDataCell(child: Text(data[index].id.toString())),
              PaginationDataCell(label: data[index].name),
              PaginationDataCell(label: '${data[index].count.toString()} pcs.'),
              PaginationDataCell(label: data[index].datetime?.toLocalString(AppConstants.localDateTimeFormat)),
              const PaginationDataCell(child: Row(mainAxisSize: MainAxisSize.min, children: [])),
            ],
          );
        }),
        loading: loading,
      ),
    );
  }
}

class _LogisticInvoicesEmptyView extends StatelessWidget {
  const _LogisticInvoicesEmptyView();

  @override
  Widget build(BuildContext context) {
    final bool loading = context.select<LogisticInvoicesBloc, bool>((bloc) => bloc.state.loading);
    if (loading) {
      return const Center(child: LoadingIndicator());
    }

    final error = context.select<LogisticInvoicesBloc, Object?>((bloc) => bloc.state.error);
    if (error != null) {}

    return const SizedBox.shrink();
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar();

  @override
  Widget build(BuildContext context) {
    final metadata = context.select<LogisticInvoicesBloc, PageMetadata>((bloc) => bloc.state.metadata);
    final currentPage = context.select<LogisticInvoicesBloc, int>((bloc) => bloc.state.currentPage);

    return PaginationDataTableFooter(
      totalPages: metadata.totalPages,
      currentPage: currentPage,
      onPageChanged: (page) {
        context.read<LogisticInvoicesBloc>().add(LogisticsInvoicesPageChanged(page: page));
      },
      onPreviousPage: () {
        context.read<LogisticInvoicesBloc>().add(const LogisticsInvoicesPreviousPage());
      },
      onNextPage: () {
        context.read<LogisticInvoicesBloc>().add(const LogisticsInvoicesNextPage());
      },
    );
  }
}
