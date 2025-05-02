import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/presentation.dart';
import 'package:melegush/src/utils/utils.dart';

import 'logic/my_invoice_bloc.dart';
import 'logic/my_invoice_event.dart';
import 'logic/my_invoice_state.dart';
import 'widgets/invoice_filter_sheet.dart';

class FinanceMyInvoiceScreen extends StatelessWidget {
  const FinanceMyInvoiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return FinanceInvoiceBloc(financeRepository: RepositoryProvider.of(context))..add(const FinanceInvoiceFetch());
      },
      child: const _FinanceMyInvoiceView(),
    );
  }
}

class _FinanceMyInvoiceView extends StatelessWidget {
  const _FinanceMyInvoiceView();

  Future<void> _showFilterSheet(BuildContext context) async {
    final filter = context.read<FinanceInvoiceBloc>().state.filter;

    final result = await showCommonBottomSheet<FinanceInvoiceFilter>(
      context: context,
      isScrollControlled: false,
      builder: (context) {
        return InvoiceFilterSheet(filter: filter, hasFilter: filter != const FinanceInvoiceFilter());
      },
    );
    if (result != null && context.mounted) {
      context.read<FinanceInvoiceBloc>().add(FinanceInvoiceFilterChanged(filter: result));
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasMetadata = context.select<FinanceInvoiceBloc, bool>((bloc) => bloc.state.metadata.totalPages > 0);

    return Scaffold(
      appBar: AppToolbar(
        leading: const MainDrawerButton(),
        actions: [
          Builder(
            builder: (context) {
              bool hasFilters = context.select<FinanceInvoiceBloc, bool>(
                (bloc) => bloc.state.filter != const FinanceInvoiceFilter(),
              );
              return Visibility(
                visible: true,
                child: FilterIconButton(isActive: hasFilters, onPressed: () => _showFilterSheet(context)),
              );
            },
          ),
        ],
      ),
      body: const _FinanceInvoiceContentView(),
      bottomNavigationBar: hasMetadata ? const _BottomBar() : null,
    );
  }
}

class _FinanceInvoiceContentView extends StatefulWidget {
  const _FinanceInvoiceContentView();

  @override
  State<_FinanceInvoiceContentView> createState() => _FinanceInvoiceContentViewState();
}

class _FinanceInvoiceContentViewState extends State<_FinanceInvoiceContentView> {
  late final TextEditingController _searchController;
  late final FocusNode _searchFocusNode;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _searchFocusNode = FocusNode();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = context.select<FinanceInvoiceBloc, List<FinanceInvoiceData>>((bloc) => bloc.state.data);
    final loading = context.select<FinanceInvoiceBloc, bool>((bloc) => bloc.state.loading);
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final localizations = context.localizations;

    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: Spacing.medium),
          titleTextStyle: textTheme.titleLarge,
          title: Text(localizations.myInvoicesScreenTitle),
        ),
        Expanded(
          child: SingleChildScrollView(
            child: SafeArea(
              top: false,
              bottom: false,
              minimum: const EdgeInsets.all(Spacing.medium),
              child: Column(
                spacing: Spacing.medium,
                children: [
                  SearchInputField(
                    controller: _searchController,
                    focusNode: _searchFocusNode,
                    hintText: localizations.searchFieldHint,
                    onChanged: (value) {
                      context.read<FinanceInvoiceBloc>().add(FinanceInvoiceSearchQueryChanged(query: value));
                    },
                    onSearch: (value) {
                      context.read<FinanceInvoiceBloc>().add(FinanceInvoiceSearchQueryChanged(query: value));
                    },
                    onClear: () {
                      _searchController.clear();
                      _searchFocusNode.unfocus();
                      context.read<FinanceInvoiceBloc>().add(const FinanceInvoiceSearchQueryChanged(query: ' '));
                    },
                  ),
                  PaginationDataTable(
                    columns: [
                      PaginationDataColumn(label: localizations.idColumnLabel),
                      PaginationDataColumn(label: localizations.nameColumnLabel),
                      PaginationDataColumn(label: localizations.statusColumnLabel),
                      PaginationDataColumn(label: localizations.amountColumnLabel),
                      PaginationDataColumn(label: localizations.paidColumnLabel),
                      PaginationDataColumn(label: localizations.balanceColumnLabel),
                      PaginationDataColumn(label: localizations.dateAndTimeColumnLabel),
                    ],
                    rows: List.generate(data.length, (index) {
                      return PaginationDataRow(
                        children: [
                          PaginationDataCell(child: Text(data[index].id.toString())),
                          PaginationDataCell(label: data[index].name),
                          PaginationDataCell(
                            label: switch (data[index].status) {
                              InvoiceStatus.unpaid => localizations.unpaidStatusLabel,
                              InvoiceStatus.paid => localizations.paidStatusLabel,
                              InvoiceStatus.partiallyPaid => localizations.partiallyPaidStatusLabel,
                            },
                          ),
                          PaginationDataCell(label: '${data[index].totalAmountInDefault} ${data[index].currency.code}'),
                          PaginationDataCell(label: '${data[index].paidInDefault} ${data[index].currency.code}'),
                          PaginationDataCell(label: data[index].balance.toString()),
                          PaginationDataCell(
                              label: data[index].datetime.toLocalString(AppConstants.localDateTimeFormat)),
                        ],
                      );
                    }),
                    loading: loading,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar();

  @override
  Widget build(BuildContext context) {
    final metadata = context.select<FinanceInvoiceBloc, PageMetadata>((bloc) => bloc.state.metadata);
    final currentPage = context.select<FinanceInvoiceBloc, int>((bloc) => bloc.state.currentPage);

    return PaginationDataTableFooter(
      totalPages: metadata.totalPages,
      currentPage: currentPage,
      onPageChanged: (page) {
        context.read<FinanceInvoiceBloc>().add(FinancesInvoicePageChanged(page: page));
      },
      onPreviousPage: () {
        context.read<FinanceInvoiceBloc>().add(const FinancesInvoicePreviousPage());
      },
      onNextPage: () {
        context.read<FinanceInvoiceBloc>().add(const FinancesInvoiceNextPage());
      },
    );
  }
}
