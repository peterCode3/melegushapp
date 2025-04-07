import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/data/model/logistic/invoice_model.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/presentation.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/constants.dart';
import 'package:melegush/src/utils/extensions/build_context_extensions.dart';
import 'package:melegush/src/utils/extensions/date_time_extensions.dart';
import 'package:ui_components/ui_components.dart';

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

class _LogisticInvoicesContentView extends StatefulWidget {
  const _LogisticInvoicesContentView();

  @override
  State<_LogisticInvoicesContentView> createState() => _LogisticInvoicesContentViewState();
}

class _LogisticInvoicesContentViewState extends State<_LogisticInvoicesContentView> {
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
    final data = context.select<LogisticInvoicesBloc, List<LogisticInvoiceData>>((bloc) => bloc.state.data);
    final loading = context.select<LogisticInvoicesBloc, bool>((bloc) => bloc.state.loading);
    final localizations = context.localizations;
    final ThemeData(:colorScheme, :textTheme) = context.theme;

    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: Spacing.medium),
          titleTextStyle: textTheme.titleLarge,
          title: Text(localizations.invoicesScreenTitle),
          trailing: ElevatedButton.icon(
            style: ElevatedButtonSecondaryStyle(context, visualDensity: VisualDensity.comfortable, expanded: false),
            onPressed: () => context.push('/logistic/invoice/create'),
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
                        (value) =>
                            context.read<LogisticInvoicesBloc>().add(LogisticInvoicesSearchQueryChanged(query: value)),
                    onSearch:
                        (value) =>
                            context.read<LogisticInvoicesBloc>().add(LogisticInvoicesSearchQueryChanged(query: value)),
                    onClear: () {
                      _searchController.clear();
                      _searchFocusNode.unfocus();
                      context.read<LogisticInvoicesBloc>().add(const LogisticInvoicesSearchQueryChanged(query: ' '));
                    },
                  ),
                  PaginationDataTable(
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
                          PaginationDataCell(
                            label: data[index].datetime?.toLocalString(AppConstants.localDateTimeFormat),
                          ),
                          PaginationDataCell(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  style: IconButton.styleFrom(
                                    foregroundColor: colorScheme.onPrimaryContainer,
                                    visualDensity: VisualDensity.compact,
                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  onPressed: () {
                                    showFullScreenNetworkPdf(context, 'url here');
                                  },
                                  icon: const SvgIcon(SvgIcons.eye),
                                ),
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
