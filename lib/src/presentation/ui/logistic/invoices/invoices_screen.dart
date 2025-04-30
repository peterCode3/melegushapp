import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/presentation.dart';
import 'package:melegush/src/presentation/ui/vehicle_list/vehicle_list_sheet.dart';
import 'package:melegush/src/utils/constants.dart';
import 'package:melegush/src/utils/extensions/build_context_extensions.dart';
import 'package:melegush/src/utils/extensions/date_time_extensions.dart';

import 'logic/invoices_bloc.dart';
import 'logic/invoices_event.dart';

class LogisticInvoicesScreen extends StatelessWidget {
  const LogisticInvoicesScreen({super.key});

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

  Future<void> _delete(BuildContext context, int id) async {
    final result = await showCommonBottomSheet<bool>(
      context: context,
      isScrollControlled: false,
      builder: (context) => const DeleteSheet(),
    );
    if ((result ?? false) && context.mounted) {
      context.read<LogisticInvoicesBloc>().add(LogisticInvoicesDeleted(id));
    }
  }

  Future<void> _showVehicles(List<LogisticVehicleData> vehicles) async {
    await showCommonBottomSheet<bool>(context: context, builder: (context) => VehicleListSheet(vehicles: vehicles));
  }

  @override
  Widget build(BuildContext context) {
    final data = context.select<LogisticInvoicesBloc, List<LogisticInvoiceData>>((bloc) => bloc.state.data);
    final loading = context.select<LogisticInvoicesBloc, bool>((bloc) => bloc.state.loading);
    final localizations = context.localizations;
    final ThemeData(:colorScheme, :textTheme) = context.theme;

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
          title: Text(localizations.invoicesScreenTitle),
          trailing:
              hasPermission('logistic.add_invoice')
                  ? AddButton(onPressed: () => context.push('/logistic/invoice/create'))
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
                      PaginationDataColumn(label: localizations.idColumnLabel),
                      PaginationDataColumn(label: localizations.nameColumnLabel),
                      PaginationDataColumn(label: localizations.vehicleCountColumnLabel),
                      PaginationDataColumn(label: localizations.dateAndTimeColumnLabel),
                      PaginationDataColumn(label: localizations.actionsColumnLabel),
                    ],
                    rows: List.generate(data.length, (index) {
                      return PaginationDataRow(
                        children: [
                          PaginationDataCell(child: Text(data[index].id.toString())),
                          PaginationDataCell(label: data[index].name),
                          if (data[index].vehicles.isEmpty)
                            const PaginationDataCell(child: Text('-'))
                          else
                            PaginationDataCell(
                              label: '${data[index].vehicles.length} ${localizations.piecesUnit}',
                              onPressed: () {
                                _showVehicles(data[index].vehicles.map((e) => e.vehicle).toList(growable: false));
                              },
                            ),
                          PaginationDataCell(
                            label: data[index].datetime.toLocalString(AppConstants.localDateTimeFormat),
                          ),
                          PaginationDataCell(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (hasPermission('logistic.generate_invoice'))
                                  ViewIconButton(
                                    onPressed: () {
                                      context.push('/logistic/invoice/pdf/${data[index].id}');
                                    },
                                  ),
                                if (hasPermission('logistic.change_invoice'))
                                  EditIconButton(
                                    onPressed: () {
                                      context.push(
                                        '/logistic/invoice/edit/${data[index].id}',
                                        extra: {'invoice': data[index]},
                                      );
                                    },
                                  ),
                                if (hasPermission('logistic.delete_invoice'))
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
