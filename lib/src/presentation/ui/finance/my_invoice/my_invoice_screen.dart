import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/presentation.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

import 'logic/my_invoice_bloc.dart';
import 'logic/my_invoice_event.dart';

class FinanceMyInvoiceScreen extends StatelessWidget {
  const FinanceMyInvoiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final hasMetadata = context.select<FinanceInvoiceBloc, bool>((bloc) => bloc.state.metadata.totalPages > 0);

    return Scaffold(
      appBar: const AppToolbar(leading: MainDrawerButton()),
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
    final data = context.select<FinanceInvoiceBloc, List<FinanceInvoiceData>>(
          (bloc) => bloc.state.data,
    );
    final loading = context.select<FinanceInvoiceBloc, bool>((bloc) => bloc.state.loading);
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final localizations = context.localizations;

    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: Spacing.medium),
          titleTextStyle: textTheme.titleLarge,
          title: Text(localizations.invoicesScreenTitle),
          trailing: AddButton(onPressed: () => context.push('/Finance/pricing/create')),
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
                    hintText: 'Search',
                    onChanged:
                        (value) =>
                        context.read<FinanceInvoiceBloc>().add(
                          FinanceInvoiceSearchQueryChanged(query: value),
                        ),
                    onSearch:
                        (value) =>
                        context.read<FinanceInvoiceBloc>().add(
                          FinanceInvoiceSearchQueryChanged(query: value),
                        ),
                    onClear: () {
                      _searchController.clear();
                      _searchFocusNode.unfocus();
                      context.read<FinanceInvoiceBloc>().add(
                        const FinanceInvoiceSearchQueryChanged(query: ' '),
                      );
                    },
                  ),
                  PaginationDataTable(
                    columns: [
                      const PaginationDataColumn(label: 'Id'),
                      const PaginationDataColumn(label: 'Name'),
                      const PaginationDataColumn(label: 'Status'),
                      const PaginationDataColumn(label: 'Finance'),
                      const PaginationDataColumn(label: 'Date and Time'),
                      const PaginationDataColumn(label: 'Actions'),
                    ],
                    rows: List.generate(data.length, (index) {
                      return PaginationDataRow(
                        children: [
                          PaginationDataCell(child: Text(data[index].id.toString())),
                          PaginationDataCell(label: data[index].name),
                          PaginationDataCell(label: data[index].status),
                          PaginationDataCell(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(children: [
                                  const Text('Amount :'),
                                  Text('${data[index].items?[index].amountInCurrency ?? ''} ${data[index].items?[index]
                                      .currency}')
                                ]),
                                Row(children: [
                                  const Text('Paid :'),
                                  Text('${data[index].paidInDefault ?? ''} ${data[index].items?[index].currency}')
                                ]),
                                Row(children: [const Text('Balance :'), Text(data[index].balance.toString())]),
                              ],
                            ),
                          ),
                          PaginationDataCell(label: data[index].datetime.toLocalString(AppConstants.localDateFormat)),
                          PaginationDataCell(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  style: IconButton.styleFrom(
                                    foregroundColor: colorScheme.secondary,
                                    visualDensity: VisualDensity.compact,
                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  onPressed: () {
                                    context.push(
                                      '/Finance/pricing/edit/${data[index].id}',
                                      extra: {'invoice': data[index]},
                                    );
                                  },
                                  icon: const SvgIcon(SvgIcons.edit),
                                ),
                                IconButton(
                                  style: IconButton.styleFrom(
                                    foregroundColor: colorScheme.error,
                                    visualDensity: VisualDensity.compact,
                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  onPressed: () {},
                                  icon: const SvgIcon(SvgIcons.delete),
                                ),
                              ],
                            ),
                          ),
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
