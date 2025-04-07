import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/data/model/logistic/customer_invoice_model.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/presentation.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

import 'logic/customer_invoice_bloc.dart';
import 'logic/customer_invoice_event.dart';

class LogisticCustomerInvoiceScreen extends StatelessWidget {
  const LogisticCustomerInvoiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return LogisticCustomerInvoiceBloc(logisticRepository: RepositoryProvider.of(context))
          ..add(const LogisticCustomerInvoiceFetch());
      },
      child: const _LogisticCustomerInvoiceView(),
    );
  }
}

class _LogisticCustomerInvoiceView extends StatelessWidget {
  const _LogisticCustomerInvoiceView();

  @override
  Widget build(BuildContext context) {
    final hasMetadata = context.select<LogisticCustomerInvoiceBloc, bool>((bloc) => bloc.state.metadata.totalPages > 0);

    return Scaffold(
      appBar: const AppToolbar(leading: MainDrawerButton()),
      body: const _LogisticCustomerInvoiceContentView(),
      bottomNavigationBar: hasMetadata ? const _BottomBar() : null,
    );
  }
}

class _LogisticCustomerInvoiceContentView extends StatefulWidget {
  const _LogisticCustomerInvoiceContentView();

  @override
  State<_LogisticCustomerInvoiceContentView> createState() => _LogisticCustomerInvoiceContentViewState();
}

class _LogisticCustomerInvoiceContentViewState extends State<_LogisticCustomerInvoiceContentView> {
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
    final data = context.select<LogisticCustomerInvoiceBloc, List<LogisticCustomerInvoiceData>>(
      (bloc) => bloc.state.data,
    );
    final loading = context.select<LogisticCustomerInvoiceBloc, bool>((bloc) => bloc.state.loading);
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final localizations = context.localizations;

    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: Spacing.medium),
          titleTextStyle: textTheme.titleLarge,
          title: Text(localizations.customerInvoicesScreenTitle),
          trailing: ElevatedButton.icon(
            style: ElevatedButtonSecondaryStyle(context, visualDensity: VisualDensity.comfortable, expanded: false),
            onPressed: () => context.push('/logistic/pricing/create'),
            icon: const SvgIcon(SvgIcons.add),
            label: const Text('Add'),
          ),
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
                        (value) => context.read<LogisticCustomerInvoiceBloc>().add(
                          LogisticCustomerInvoiceSearchQueryChanged(query: value),
                        ),
                    onSearch:
                        (value) => context.read<LogisticCustomerInvoiceBloc>().add(
                          LogisticCustomerInvoiceSearchQueryChanged(query: value),
                        ),
                    onClear: () {
                      _searchController.clear();
                      _searchFocusNode.unfocus();
                      context.read<LogisticCustomerInvoiceBloc>().add(
                        const LogisticCustomerInvoiceSearchQueryChanged(query: ' '),
                      );
                    },
                  ),
                  PaginationDataTable(
                    columns: [
                      const PaginationDataColumn(label: 'Id'),
                      const PaginationDataColumn(label: 'Type'),
                      const PaginationDataColumn(label: 'Date'),
                      const PaginationDataColumn(label: 'Actions'),
                    ],
                    rows: List.generate(data.length, (index) {
                      return PaginationDataRow(
                        children: [
                          PaginationDataCell(child: Text(data[index].id.toString())),
                          PaginationDataCell(label: data[index].type?.name),
                          PaginationDataCell(label: data[index].date?.toLocalString(AppConstants.localDateFormat)),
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
                                  onPressed: () {},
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

class _LogisticCustomerInvoiceEmptyView extends StatelessWidget {
  const _LogisticCustomerInvoiceEmptyView();

  @override
  Widget build(BuildContext context) {
    final bool loading = context.select<LogisticCustomerInvoiceBloc, bool>((bloc) => bloc.state.loading);
    if (loading) {
      return const Center(child: LoadingIndicator());
    }

    final error = context.select<LogisticCustomerInvoiceBloc, Object?>((bloc) => bloc.state.error);
    if (error != null) {}

    return const SizedBox.shrink();
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar();

  @override
  Widget build(BuildContext context) {
    final metadata = context.select<LogisticCustomerInvoiceBloc, PageMetadata>((bloc) => bloc.state.metadata);
    final currentPage = context.select<LogisticCustomerInvoiceBloc, int>((bloc) => bloc.state.currentPage);

    return PaginationDataTableFooter(
      totalPages: metadata.totalPages,
      currentPage: currentPage,
      onPageChanged: (page) {
        context.read<LogisticCustomerInvoiceBloc>().add(LogisticsCustomerInvoicePageChanged(page: page));
      },
      onPreviousPage: () {
        context.read<LogisticCustomerInvoiceBloc>().add(const LogisticsCustomerInvoicePreviousPage());
      },
      onNextPage: () {
        context.read<LogisticCustomerInvoiceBloc>().add(const LogisticsCustomerInvoiceNextPage());
      },
    );
  }
}
