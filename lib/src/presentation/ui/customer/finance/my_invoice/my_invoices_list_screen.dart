import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/logic/pagination/pagination_event.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/utils.dart';

import 'logic/my_invoices_list_bloc.dart';

class FinanceMyInvoicesListScreen extends StatelessWidget {
  const FinanceMyInvoicesListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return FinanceMyInvoicesListBloc(financeRepository: RepositoryProvider.of(context))
          ..add(const PaginationListFetch());
      },
      child: const _FinanceMyInvoicesListView(),
    );
  }
}

class _FinanceMyInvoicesListView extends StatelessWidget {
  const _FinanceMyInvoicesListView();

  @override
  Widget build(BuildContext context) {
    final localizations = context.localizations;

    return Scaffold(
      appBar: AppToolbar(title: Text(localizations.myInvoicesScreenTitle)),
      body: const _FinanceMyInvoicesListContentView(),
    );
  }
}

class _FinanceMyInvoicesListContentView extends StatefulWidget {
  const _FinanceMyInvoicesListContentView();

  @override
  State<_FinanceMyInvoicesListContentView> createState() => _FinanceMyInvoicesListContentViewState();
}

class _FinanceMyInvoicesListContentViewState extends State<_FinanceMyInvoicesListContentView> {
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
    final localizations = context.localizations;
    final mediaQueryPadding = context.mediaQueryPadding;
    final data = context.select<FinanceMyInvoicesListBloc, List<FinanceInvoiceData>>((bloc) => bloc.state.data);
    final loading = context.select<FinanceMyInvoicesListBloc, bool>((bloc) => bloc.state.loading);

    return RefreshIndicator(
      onRefresh: () async => context.read<FinanceMyInvoicesListBloc>().add(const PaginationListRefresh()),
      child: LoadMoreListener(
        onScrollToEnd: () => context.read<FinanceMyInvoicesListBloc>().add(const PaginationListLoadMore()),
        child: CustomScrollView(
          slivers: [
            SliverSafeArea(
              top: false,
              bottom: false,
              minimum: const EdgeInsets.all(Spacing.medium),
              sliver: SliverToBoxAdapter(
                child: SearchInputField(
                  controller: _searchController,
                  focusNode: _searchFocusNode,
                  hintText: localizations.searchFieldHint,
                  onChanged: (value) {
                    context.read<FinanceMyInvoicesListBloc>().add(PaginationListSearchQueryChanged(query: value));
                  },
                  onSearch: (value) {
                    context.read<FinanceMyInvoicesListBloc>().add(PaginationListSearchQueryChanged(query: value));
                  },
                  onClear: () {
                    _searchController.clear();
                    _searchFocusNode.unfocus();
                    context.read<FinanceMyInvoicesListBloc>().add(const PaginationListSearchQueryChanged(query: ''));
                  },
                ),
              ),
            ),
            if (data.isNotEmpty)
              SliverSafeArea(
                top: false,
                bottom: false,
                minimum: const EdgeInsets.symmetric(horizontal: Spacing.medium),
                sliver: SliverList.separated(
                  itemCount: data.length,
                  separatorBuilder: (context, index) {
                    return const Gap(Spacing.medium);
                  },
                  itemBuilder: (context, index) {
                    final invoiceData = data[index];
                    return _MyInvoiceItemView(data: invoiceData);
                  },
                ),
              )
            else if (!loading)
              SliverSafeArea(
                top: false,
                bottom: false,
                minimum: const EdgeInsets.all(Spacing.normal),
                sliver: SliverToBoxAdapter(child: EmptyDataView(title: context.localizations.noDataFoundMessage)),
              ),
            if (loading)
              const SliverSafeArea(
                top: false,
                bottom: false,
                minimum: EdgeInsets.all(Spacing.normal),
                sliver: SliverToBoxAdapter(child: LoadingIndicator()),
              ),
            SliverGap(mediaQueryPadding.bottom + Spacing.medium),
          ],
        ),
      ),
    );
  }
}

class _MyInvoiceItemView extends StatelessWidget {
  const _MyInvoiceItemView({required this.data});

  final FinanceInvoiceData data;

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme, :extension) = context.theme;
    final statusColor = extension<StatusColor>()!;
    final localizations = context.localizations;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.normal),
        child: Column(
          spacing: Spacing.small,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(data.name, style: textTheme.bodyLarge),
            Table(
              textBaseline: TextBaseline.alphabetic,
              defaultVerticalAlignment: TableCellVerticalAlignment.baseline,
              columnWidths: {0: const FlexColumnWidth(1), 1: const FlexColumnWidth(2)},
              children: [
                TableRow(
                  children: [
                    TableCell(
                      child: Text(
                        localizations.statusColumnLabel,
                        style: TextStyle(color: colorScheme.onSurfaceVariant),
                      ),
                    ),
                    TableCell(
                      child: Text(
                        switch (data.status) {
                          InvoiceStatus.unpaid => localizations.unpaidStatusLabel,
                          InvoiceStatus.paid => localizations.paidStatusLabel,
                          InvoiceStatus.partiallyPaid => localizations.partiallyPaidStatusLabel,
                        },
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: switch (data.status) {
                            InvoiceStatus.unpaid => statusColor.inProgress,
                            InvoiceStatus.paid => statusColor.success,
                            InvoiceStatus.partiallyPaid => statusColor.pending,
                          },
                        ),
                      ),
                    ),
                  ],
                ),
                TableRow(
                  children: [
                    TableCell(
                      child: Text(
                        localizations.amountColumnLabel,
                        style: TextStyle(color: colorScheme.onSurfaceVariant),
                      ),
                    ),
                    TableCell(child: Text('${data.totalAmountInDefault.toStringAsFixed(2)} ${data.currency.code}')),
                  ],
                ),
                TableRow(
                  children: [
                    TableCell(
                      child: Text(localizations.paidColumnLabel, style: TextStyle(color: colorScheme.onSurfaceVariant)),
                    ),
                    TableCell(child: Text('${data.paidInDefault.toStringAsFixed(2)} ${data.currency.code}')),
                  ],
                ),
                TableRow(
                  children: [
                    TableCell(
                      child: Text(
                        localizations.balanceColumnLabel,
                        style: TextStyle(color: colorScheme.onSurfaceVariant),
                      ),
                    ),
                    TableCell(child: Text('${data.balance.toStringAsFixed(2)} ${data.currency.code}')),
                  ],
                ),
                TableRow(
                  children: [
                    TableCell(
                      child: Text(
                        localizations.dateAndTimeColumnLabel,
                        style: TextStyle(color: colorScheme.onSurfaceVariant),
                      ),
                    ),
                    TableCell(child: Text(data.datetime.toLocalString(AppConstants.localDateTimeFormat))),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
