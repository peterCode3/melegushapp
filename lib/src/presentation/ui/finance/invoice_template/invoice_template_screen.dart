import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/presentation.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

import 'logic/finance_invoice_template_bloc.dart';
import 'logic/finance_invoice_template_event.dart';

class FinanceInvoiceTemplateScreen extends StatelessWidget {
  const FinanceInvoiceTemplateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final hasMetadata = context.select<FinanceInvoiceTemplateBloc, bool>((bloc) => bloc.state.metadata.totalPages > 0);

    return Scaffold(
      appBar: const AppToolbar(leading: MainDrawerButton()),
      body: const FinanceInvoiceTemplateContentView(),
      bottomNavigationBar: hasMetadata ? const _BottomBar() : null,
    );
  }
}

class FinanceInvoiceTemplateContentView extends StatefulWidget {
  const FinanceInvoiceTemplateContentView({super.key});

  @override
  State<FinanceInvoiceTemplateContentView> createState() => FinanceInvoiceTemplateContentViewState();
}

class FinanceInvoiceTemplateContentViewState extends State<FinanceInvoiceTemplateContentView> {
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
      context.read<FinanceInvoiceTemplateBloc>().add(FinanceInvoiceTemplateDelete(id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = context.select<FinanceInvoiceTemplateBloc, List<FinanceInvoiceTemplateData>>(
      (bloc) => bloc.state.data,
    );
    final loading = context.select<FinanceInvoiceTemplateBloc, bool>((bloc) => bloc.state.loading);
    final ThemeData(:colorScheme, :textTheme) = context.theme;

    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: Spacing.medium),
          titleTextStyle: textTheme.titleLarge,
          title: const Text("Templates"),
          trailing: AddButton(onPressed: () => context.push('/finance/customer-invoice/detail-template/create')),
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
                        (value) => context.read<FinanceInvoiceTemplateBloc>().add(
                          FinanceInvoiceTemplateSearchQueryChanged(query: value),
                        ),
                    onSearch:
                        (value) => context.read<FinanceInvoiceTemplateBloc>().add(
                          FinanceInvoiceTemplateSearchQueryChanged(query: value),
                        ),
                    onClear: () {
                      _searchController.clear();
                      _searchFocusNode.unfocus();
                      context.read<FinanceInvoiceTemplateBloc>().add(
                        const FinanceInvoiceTemplateSearchQueryChanged(query: ' '),
                      );
                    },
                  ),
                  PaginationDataTable(
                    columns: [
                      const PaginationDataColumn(label: 'Id'),
                      const PaginationDataColumn(label: 'Name'),
                      const PaginationDataColumn(label: 'Actions'),
                    ],
                    rows: List.generate(data.length, (index) {
                      return PaginationDataRow(
                        children: [
                          PaginationDataCell(child: Text(data[index].id.toString())),
                          PaginationDataCell(label: data[index].name),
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
    final metadata = context.select<FinanceInvoiceTemplateBloc, PageMetadata>((bloc) => bloc.state.metadata);
    final currentPage = context.select<FinanceInvoiceTemplateBloc, int>((bloc) => bloc.state.currentPage);

    return PaginationDataTableFooter(
      totalPages: metadata.totalPages,
      currentPage: currentPage,
      onPageChanged: (page) {
        context.read<FinanceInvoiceTemplateBloc>().add(FinanceInvoiceTemplatePageChanged(page: page));
      },
      onPreviousPage: () {
        context.read<FinanceInvoiceTemplateBloc>().add(const FinanceInvoiceTemplatePreviousPage());
      },
      onNextPage: () {
        context.read<FinanceInvoiceTemplateBloc>().add(const FinanceInvoiceTemplateNextPage());
      },
    );
  }
}
