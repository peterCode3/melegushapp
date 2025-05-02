import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/helpers/user_permission_helper.dart';
import 'package:melegush/src/presentation/presentation.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/presentation/ui/vehicle_list/vehicle_list_sheet.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

import 'logic/shipment_bloc.dart';
import 'logic/shipment_event.dart';

class ShipmentsScreen extends StatelessWidget {
  const ShipmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final hasMetadata = context.select<ShipmentsBloc, bool>((bloc) => bloc.state.metadata.totalPages > 0);

    return Scaffold(
      appBar: const AppToolbar(leading: MainDrawerButton()),
      body: const _ShipmentsContentView(),
      bottomNavigationBar: hasMetadata ? const _BottomBar() : null,
    );
  }
}

class _ShipmentsContentView extends StatefulWidget {
  const _ShipmentsContentView();

  @override
  State<_ShipmentsContentView> createState() => _ShipmentsContentViewState();
}

class _ShipmentsContentViewState extends State<_ShipmentsContentView> {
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
      context.read<ShipmentsBloc>().add(ShipmentDeleted(id));
    }
  }

  Future<void> _showVehicles(List<LogisticVehicleData> vehicles) async {
    await showCommonBottomSheet<bool>(context: context, builder: (context) => VehicleListSheet(vehicles: vehicles));
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme, :extension) = context.theme;
    final statusColor = extension<StatusColor>()!;
    final data = context.select<ShipmentsBloc, List<ShipmentData>>((bloc) => bloc.state.data);
    final loading = context.select<ShipmentsBloc, bool>((bloc) => bloc.state.loading);
    final localizations = context.localizations;

    final hasPermission = context.select<UserProfileBloc, UserPermissionChecker>((bloc) => bloc.permissionChecker);

    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: Spacing.medium),
          titleTextStyle: textTheme.titleLarge,
          title: Text(localizations.shipmentScreenTitle),
          trailing:
              hasPermission(UserPermissionConstants.addShipment)
                  ? AddButton(onPressed: () => context.push('/shipment/shipment/create'))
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
                    onChanged: (value) => context.read<ShipmentsBloc>().add(ShipmentSearchQueryChanged(query: value)),
                    onSearch: (value) => context.read<ShipmentsBloc>().add(ShipmentSearchQueryChanged(query: value)),
                    onClear: () {
                      _searchController.clear();
                      _searchFocusNode.unfocus();
                      context.read<ShipmentsBloc>().add(const ShipmentSearchQueryChanged(query: ' '));
                    },
                  ),
                  PaginationDataTable(
                    columns: [
                      PaginationDataColumn(label: localizations.idColumnLabel),
                      PaginationDataColumn(label: localizations.shipmentTypeColumnLabel),
                      PaginationDataColumn(label: localizations.transportCompanyColumnLabel),
                      PaginationDataColumn(label: localizations.vehiclesColumnLabel, minWidth: 84),
                      PaginationDataColumn(label: localizations.dateAndTimeColumnLabel),
                      PaginationDataColumn(label: localizations.completedColumnLabel),
                      PaginationDataColumn(label: localizations.actionsColumnLabel),
                    ],
                    rows: List.generate(data.length, (index) {
                      return PaginationDataRow(
                        children: [
                          PaginationDataCell(child: Text(data[index].id.toString(), style: textTheme.titleSmall)),
                          PaginationDataCell(label: data[index].shipmentType.name.defaultValue),
                          if (data[index].company == null)
                            const PaginationDataCell(child: Center(child: Text('-')))
                          else
                            PaginationDataCell(label: data[index].company?.name),
                          if (data[index].vehicles.isEmpty)
                            const PaginationDataCell(child: Text('-'))
                          else
                            PaginationDataCell(
                              label: localizations.vehiclesCountLabel(data[index].vehicles.length),
                              onPressed: () {
                                _showVehicles(data[index].vehicles.map((e) => e.vehicle).toList(growable: false));
                              },
                            ),
                          PaginationDataCell(
                            label: data[index].datetime.toLocalString(AppConstants.localDateTimeFormat),
                          ),
                          PaginationDataCell(
                            child:
                                data[index].completed
                                    ? Row(
                                      spacing: Spacing.small,
                                      children: [
                                        CircleAvatar(
                                          radius: 12,
                                          backgroundColor: statusColor.success,
                                          foregroundColor: Colors.white,
                                          child: const SvgIcon(SvgIcons.check, size: 16),
                                        ),
                                        if (data[index].completeDatetime != null)
                                          Flexible(
                                            child: Text(
                                              data[index].completeDatetime!.toLocalString(
                                                AppConstants.localDateTimeFormat,
                                              ),
                                            ),
                                          ),
                                      ],
                                    )
                                    : CircleAvatar(
                                      radius: 12,
                                      backgroundColor: statusColor.inProgress,
                                      foregroundColor: Colors.white,
                                      child: const SvgIcon(SvgIcons.close, size: 16),
                                    ),
                          ),
                          PaginationDataCell(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ViewIconButton(
                                  onPressed: () {
                                    context.push(
                                      '/shipment/shipment/view/${data[index].id}',
                                      extra: {'shipmentData': data[index]},
                                    );
                                  },
                                ),
                                if (hasPermission(UserPermissionConstants.editShipment))
                                  EditIconButton(
                                    onPressed: () {
                                      context.push(
                                        '/shipment/shipment/edit/${data[index].id}',
                                        extra: {'shipmentData': data[index]},
                                      );
                                    },
                                  ),
                                if (hasPermission(UserPermissionConstants.deleteShipment))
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
    final metadata = context.select<ShipmentsBloc, PageMetadata>((bloc) => bloc.state.metadata);
    final currentPage = context.select<ShipmentsBloc, int>((bloc) => bloc.state.currentPage);

    return PaginationDataTableFooter(
      totalPages: metadata.totalPages,
      currentPage: currentPage,
      onPageChanged: (page) => context.read<ShipmentsBloc>().add(ShipmentPageChanged(page: page)),
      onPreviousPage: () => context.read<ShipmentsBloc>().add(const ShipmentPreviousPage()),
      onNextPage: () => context.read<ShipmentsBloc>().add(const ShipmentNextPage()),
    );
  }
}
