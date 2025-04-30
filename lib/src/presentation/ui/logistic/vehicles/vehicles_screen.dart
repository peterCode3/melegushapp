import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/presentation.dart';
import 'package:melegush/src/presentation/ui/logistic/vehicles/logic/vehicles_state.dart';
import 'package:melegush/src/utils/utils.dart';

import 'logic/vehicles_bloc.dart';
import 'logic/vehicles_event.dart';
import 'widgets/vehicles_filter_sheet.dart';

class LogisticVehiclesScreen extends StatelessWidget {
  const LogisticVehiclesScreen({super.key});

  Future<void> _showFilterSheet(BuildContext context) async {
    final state = context.read<LogisticVehiclesBloc>().state;

    final result = await showCommonBottomSheet<LogisticVehiclesFilter>(
      context: context,
      isScrollControlled: false,
      builder: (context) {
        return LogisticVehiclesFilterSheet(
          filter: state.filter,
          filterData: state.filterData.data,
          hasFilter: state.filter != const LogisticVehiclesFilter(),
        );
      },
    );
    if (result != null && context.mounted) {
      context.read<LogisticVehiclesBloc>().add(LogisticVehiclesFilterChanged(filter: result));
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasMetadata = context.select<LogisticVehiclesBloc, bool>((bloc) => bloc.state.metadata.totalPages > 0);

    return Scaffold(
      appBar: AppToolbar(
        leading: const MainDrawerButton(),
        actions: [
          Builder(
            builder: (context) {
              bool hasFilters = context.select<LogisticVehiclesBloc, bool>(
                (bloc) => bloc.state.filter != const LogisticVehiclesFilter(),
              );
              return Visibility(
                visible: true,
                child: FilterIconButton(isActive: hasFilters, onPressed: () => _showFilterSheet(context)),
              );
            },
          ),
        ],
      ),
      body: const _LogisticVehiclesContentView(),
      bottomNavigationBar: hasMetadata ? const _BottomBar() : null,
    );
  }
}

class _LogisticVehiclesContentView extends StatefulWidget {
  const _LogisticVehiclesContentView();

  @override
  State<_LogisticVehiclesContentView> createState() => _LogisticVehiclesContentViewState();
}

class _LogisticVehiclesContentViewState extends State<_LogisticVehiclesContentView> {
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
      context.read<LogisticVehiclesBloc>().add(LogisticVehicleDeleted(id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final data = context.select<LogisticVehiclesBloc, List<LogisticVehicleData>>((bloc) => bloc.state.data);
    final loading = context.select<LogisticVehiclesBloc, bool>((bloc) => bloc.state.loading);
    final languageCode = context.locale.languageCode;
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
          title: Text(localizations.vehiclesScreenTitle),
          trailing:
              hasPermission('logistic.add_vehicle')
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
                        (value) =>
                            context.read<LogisticVehiclesBloc>().add(LogisticVehicleSearchQueryChanged(query: value)),
                    onSearch:
                        (value) =>
                            context.read<LogisticVehiclesBloc>().add(LogisticVehicleSearchQueryChanged(query: value)),
                    onClear: () {
                      _searchController.clear();
                      _searchFocusNode.unfocus();
                      context.read<LogisticVehiclesBloc>().add(const LogisticVehicleSearchQueryChanged(query: ' '));
                    },
                  ),
                  PaginationDataTable(
                    columns: [
                      PaginationDataColumn(label: localizations.idColumnLabel),
                      PaginationDataColumn(label: localizations.vehicleMakeColumnLabel),
                      PaginationDataColumn(label: localizations.vinColumnLabel, hasCopyOption: true),
                      PaginationDataColumn(label: localizations.deliveryDestinationsColumnLabel, maxWidth: 120),
                      PaginationDataColumn(label: localizations.customerColumnLabel, maxWidth: 120),
                      PaginationDataColumn(label: localizations.statusColumnLabel),
                      PaginationDataColumn(label: localizations.actionsColumnLabel),
                    ],
                    rows: List.generate(data.length, (index) {
                      return PaginationDataRow(
                        children: [
                          PaginationDataCell(child: Text(data[index].id.toString(), style: textTheme.titleSmall)),
                          PaginationDataCell(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(data[index].manufacturer),
                                if (data[index].characteristics?.color != null)
                                  Text('${data[index].characteristics?.color}, ${data[index].characteristics?.year}'),
                              ],
                            ),
                          ),
                          PaginationDataCell(label: data[index].vin),
                          if (data[index].destination != null)
                            PaginationDataCell(
                              label:
                                  '${data[index].destination!.country.byLocale(languageCode)}, ${data[index].destination!.city.byLocale(languageCode)}',
                            )
                          else
                            PaginationDataCell(
                              child: Text(localizations.notSpecifiedLabel, style: TextStyle(color: colorScheme.error)),
                            ),
                          PaginationDataCell(label: data[index].customer?.fullName),
                          PaginationDataCell(label: data[index].status?.status?.name.byLocale(languageCode)),
                          PaginationDataCell(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (hasPermission('logistic.change_vehicle'))
                                  ViewIconButton(
                                    onPressed: () {
                                      context.push(
                                        '/logistic/vehicle/view/${data[index].id}',
                                        extra: {'vehicleData': data[index]},
                                      );
                                    },
                                  ),
                                EditIconButton(
                                  onPressed: () {
                                    context.push(
                                      '/logistic/vehicle/edit/${data[index].id}',
                                      extra: {'vehicleData': data[index]},
                                    );
                                  },
                                ),
                                if (hasPermission('logistic.delete_vehicle'))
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
    final metadata = context.select<LogisticVehiclesBloc, PageMetadata>((bloc) => bloc.state.metadata);
    final currentPage = context.select<LogisticVehiclesBloc, int>((bloc) => bloc.state.currentPage);

    return PaginationDataTableFooter(
      totalPages: metadata.totalPages,
      currentPage: currentPage,
      onPageChanged: (page) => context.read<LogisticVehiclesBloc>().add(LogisticVehiclesPageChanged(page: page)),
      onPreviousPage: () => context.read<LogisticVehiclesBloc>().add(const LogisticVehiclesPreviousPage()),
      onNextPage: () => context.read<LogisticVehiclesBloc>().add(const LogisticVehiclesNextPage()),
    );
  }
}
