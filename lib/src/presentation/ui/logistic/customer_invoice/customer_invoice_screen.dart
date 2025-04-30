import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/presentation.dart';
import 'package:melegush/src/utils/utils.dart';

import 'logic/customer_invoice_bloc.dart';
import 'logic/customer_invoice_event.dart';
import 'logic/customer_invoice_state.dart';
import 'widgets/invoice_filter_sheet.dart';

class LogisticCustomerInvoiceScreen extends StatelessWidget {
  const LogisticCustomerInvoiceScreen({super.key});

  Future<void> _showFilterSheet(BuildContext context) async {
    final state = context.read<LogisticCustomerInvoiceBloc>().state;

    final result = await showCommonBottomSheet<LogisticCustomerInvoiceFilter>(
      context: context,
      isScrollControlled: false,
      builder: (context) {
        return LogisticCustomerInvoiceFilterSheet(
          filter: state.filter,
          filterData: state.filterData.data,
          hasFilter: state.filter != const LogisticCustomerInvoiceFilter(),
        );
      },
    );
    if (result != null && context.mounted) {
      context.read<LogisticCustomerInvoiceBloc>().add(LogisticCustomerInvoiceFilterChanged(filter: result));
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasMetadata = context.select<LogisticCustomerInvoiceBloc, bool>((bloc) => bloc.state.metadata.totalPages > 0);

    return Scaffold(
      appBar: AppToolbar(
        leading: const MainDrawerButton(),
        actions: [
          Builder(
            builder: (context) {
              bool hasFilters = context.select<LogisticCustomerInvoiceBloc, bool>(
                (bloc) => bloc.state.filter != const LogisticCustomerInvoiceFilter(),
              );
              return Visibility(
                visible: true,
                child: FilterIconButton(isActive: hasFilters, onPressed: () => _showFilterSheet(context)),
              );
            },
          ),
        ],
      ),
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

  Future<void> _delete(BuildContext context, int id) async {
    final result = await showCommonBottomSheet<bool>(
      context: context,
      isScrollControlled: false,
      builder: (context) => const DeleteSheet(),
    );
    if ((result ?? false) && context.mounted) {
      context.read<LogisticCustomerInvoiceBloc>().add(LogisticCustomerInvoiceDeleted(id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = context.select<LogisticCustomerInvoiceBloc, List<LogisticCustomerInvoiceData>>(
      (bloc) => bloc.state.data,
    );
    final loading = context.select<LogisticCustomerInvoiceBloc, bool>((bloc) => bloc.state.loading);
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final localizations = context.localizations;

    final userPermissions = context.select<UserProfileBloc, List<String>>((bloc) => bloc.state.data?.permissions ?? []);
    final isSuperUser = context.select<UserProfileBloc, bool>((bloc) => bloc.state.data?.isSuperuser ?? false);

    bool hasPermission(String permissionName) {
      if (isSuperUser) return true;
      final permissionRegex = RegExp(permissionName, caseSensitive: false);
      return userPermissions.any(permissionRegex.hasMatch);
    }

    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: Spacing.medium),
          titleTextStyle: textTheme.titleLarge,
          title: Text(localizations.customerInvoicesScreenTitle),
          trailing:
              hasPermission('logistic.add_pricing')
                  ? AddButton(onPressed: () => context.push('/logistic/pricing/create'))
                  : null,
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
                      PaginationDataColumn(label: localizations.idColumnLabel),
                      PaginationDataColumn(label: localizations.typeColumnLabel),
                      PaginationDataColumn(label: localizations.dateColumnLabel),
                      PaginationDataColumn(label: localizations.actionsColumnLabel),
                    ],
                    rows: List.generate(data.length, (index) {
                      return PaginationDataRow(
                        children: [
                          PaginationDataCell(child: Text(data[index].id.toString())),
                          PaginationDataCell(label: data[index].type.name),
                          PaginationDataCell(label: data[index].date.toLocalString(AppConstants.localDateFormat)),
                          PaginationDataCell(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (hasPermission('logistic.change_pricing'))
                                  EditIconButton(
                                    onPressed: () {
                                      context.push(
                                        '/logistic/pricing/edit/${data[index].id}',
                                        extra: {'invoice': data[index]},
                                      );
                                    },
                                  ),
                                if (hasPermission('logistic.delete_pricing'))
                                  DeleteIconButton(onPressed: () => _delete(context, data[index].id)),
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
