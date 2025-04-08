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

import 'logic/customer_invoice_bloc.dart';
import 'logic/customer_invoice_event.dart';

class FinanceCustomerInvoiceScreen extends StatelessWidget {
  const FinanceCustomerInvoiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final hasMetadata = context.select<FinanceCustomerInvoiceBloc, bool>((bloc) => bloc.state.metadata.totalPages > 0);

    return Scaffold(
      appBar: AppToolbar(
        leading: const MainDrawerButton(),
        actions: [
          IconButton(
            onPressed: () {
              context.push('/finance/customer-invoice/detail-template');
            },
            icon: const SvgIcon(SvgIcons.template),
          ),
        ],
      ),
      body: const _FinanceCustomerInvoiceContentView(),
      bottomNavigationBar: hasMetadata ? const _BottomBar() : null,
    );
  }
}

class _FinanceCustomerInvoiceContentView extends StatefulWidget {
  const _FinanceCustomerInvoiceContentView();

  @override
  State<_FinanceCustomerInvoiceContentView> createState() => _FinanceCustomerInvoiceContentViewState();
}

class _FinanceCustomerInvoiceContentViewState extends State<_FinanceCustomerInvoiceContentView> {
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

  Future<void> _delete(BuildContext context, int id) async {
    final result = await showCommonBottomSheet<bool>(
      context: context,
      isScrollControlled: false,
      builder: (context) => const DeleteSheet(),
    );
    if ((result ?? false) && context.mounted) {
      context.read<FinanceCustomerInvoiceBloc>().add(FinanceCustomerInvoiceDelete(id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = context.select<FinanceCustomerInvoiceBloc, List<FinanceInvoiceData>>((bloc) => bloc.state.data);
    final loading = context.select<FinanceCustomerInvoiceBloc, bool>((bloc) => bloc.state.loading);
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final localizations = context.localizations;

    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: Spacing.medium),
          titleTextStyle: textTheme.titleLarge,
          title: Text(localizations.customerInvoicesScreenTitle),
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
                        (value) => context.read<FinanceCustomerInvoiceBloc>().add(
                          FinanceCustomerInvoiceSearchQueryChanged(query: value),
                        ),
                    onSearch:
                        (value) => context.read<FinanceCustomerInvoiceBloc>().add(
                          FinanceCustomerInvoiceSearchQueryChanged(query: value),
                        ),
                    onClear: () {
                      _searchController.clear();
                      _searchFocusNode.unfocus();
                      context.read<FinanceCustomerInvoiceBloc>().add(
                        const FinanceCustomerInvoiceSearchQueryChanged(query: ' '),
                      );
                    },
                  ),
                  PaginationDataTable(
                    columns: [
                      const PaginationDataColumn(label: 'Id'),
                      const PaginationDataColumn(label: 'Name'),
                      const PaginationDataColumn(label: 'Customer'),
                      const PaginationDataColumn(label: 'Template'),
                      const PaginationDataColumn(label: 'Finance'),
                      const PaginationDataColumn(label: 'Date and Time'),
                      const PaginationDataColumn(label: 'Actions'),
                    ],
                    rows: List.generate(data.length, (index) {
                      return PaginationDataRow(
                        children: [
                          PaginationDataCell(child: Text(data[index].id.toString())),
                          PaginationDataCell(label: data[index].name),
                          PaginationDataCell(label: data[index].customer?.fullName),
                          PaginationDataCell(label: data[index].template),
                          PaginationDataCell(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(children: [const Text('Status :'), Text(data[index].status)]),
                                Row(
                                  children: [
                                    const Text('Amount :'),
                                    Text(
                                      '${data[index].items?[index].amountInCurrency ?? ''} ${data[index].items?[index].currency}',
                                    ),
                                  ],
                                ),
                                Row(
                                  children: [
                                    const Text('Paid :'),
                                    Text('${data[index].paidInDefault ?? ''} ${data[index].items?[index].currency}'),
                                  ],
                                ),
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
                                  onPressed: () {
                                    _delete(context, data[index].id);
                                  },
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
    final metadata = context.select<FinanceCustomerInvoiceBloc, PageMetadata>((bloc) => bloc.state.metadata);
    final currentPage = context.select<FinanceCustomerInvoiceBloc, int>((bloc) => bloc.state.currentPage);

    return PaginationDataTableFooter(
      totalPages: metadata.totalPages,
      currentPage: currentPage,
      onPageChanged: (page) {
        context.read<FinanceCustomerInvoiceBloc>().add(FinancesCustomerInvoicePageChanged(page: page));
      },
      onPreviousPage: () {
        context.read<FinanceCustomerInvoiceBloc>().add(const FinancesCustomerInvoicePreviousPage());
      },
      onNextPage: () {
        context.read<FinanceCustomerInvoiceBloc>().add(const FinancesCustomerInvoiceNextPage());
      },
    );
  }
}
