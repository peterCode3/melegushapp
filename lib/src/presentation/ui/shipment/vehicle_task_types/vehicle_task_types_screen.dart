import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/presentation.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/presentation/ui/shipment/vehicle_task_types/logic/vehicle_task_type_event.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

import 'logic/vehicle_task_type_bloc.dart';

class ShipmentVehicleTaskTypesScreen extends StatelessWidget {
  const ShipmentVehicleTaskTypesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final hasMetadata = context.select<VehicleTaskTypeBloc, bool>((bloc) => bloc.state.metadata.totalPages > 0);

    return Scaffold(
      appBar: const AppToolbar(leading: MainDrawerButton()),
      body: const _VehicleTaskTypeTypeContentView(),
      bottomNavigationBar: hasMetadata ? const _BottomBar() : null,
    );
  }
}

class _VehicleTaskTypeTypeContentView extends StatefulWidget {
  const _VehicleTaskTypeTypeContentView();

  @override
  State<_VehicleTaskTypeTypeContentView> createState() => _VehicleTaskTypeTypeContentViewState();
}

class _VehicleTaskTypeTypeContentViewState extends State<_VehicleTaskTypeTypeContentView> {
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
      context.read<VehicleTaskTypeBloc>().add(VehicleTaskTypeDelete(id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final data = context.select<VehicleTaskTypeBloc, List<VehicleTaskTypeData>>((bloc) => bloc.state.data);
    final loading = context.select<VehicleTaskTypeBloc, bool>((bloc) => bloc.state.loading);
    final localizations = context.localizations;
    final languageCode = context.locale.languageCode;

    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: Spacing.medium),
          titleTextStyle: textTheme.titleLarge,
          title: Text(localizations.vehicleTaskTypeScreenTitle),
          trailing: AddButton(onPressed: () => context.push('/shipment/vehicle-task-type/create')),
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
                            context.read<VehicleTaskTypeBloc>().add(VehicleTaskTypeSearchQueryChanged(query: value)),
                    onSearch:
                        (value) =>
                            context.read<VehicleTaskTypeBloc>().add(VehicleTaskTypeSearchQueryChanged(query: value)),
                    onClear: () {
                      _searchController.clear();
                      _searchFocusNode.unfocus();
                      context.read<VehicleTaskTypeBloc>().add(const VehicleTaskTypeSearchQueryChanged(query: ' '));
                    },
                  ),
                  PaginationDataTable(
                    columns: [
                      const PaginationDataColumn(label: 'Id'),
                      const PaginationDataColumn(label: 'Name'),
                      const PaginationDataColumn(label: 'Icon'),
                      const PaginationDataColumn(label: 'Actions'),
                    ],
                    rows: List.generate(data.length, (index) {
                      return PaginationDataRow(
                        children: [
                          PaginationDataCell(child: Text(data[index].id.toString(), style: textTheme.titleSmall)),
                          PaginationDataCell(label: data[index].name.byLocale(languageCode)),
                          PaginationDataCell(
                            child: Builder(
                              builder: (context) {
                                final fileUrl = data[index].icon?.file;

                                if (fileUrl == null) {
                                  return const Text('-');
                                }

                                if (fileUrl.toString().endsWith('svg')) {
                                  return SvgPicture.network(fileUrl.toString(), fit: BoxFit.cover, height: 32);
                                }

                                return NetworkImageBuilder(
                                  imageUrl: fileUrl.toString(),
                                  fit: BoxFit.cover,
                                  height: 32,
                                  placeholderBuilder: (context) => const CommonShimmer(child: Material()),
                                );
                              },
                            ),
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
                                    context.push(
                                      '/shipment/vehicle-task-type/view/${data[index].id}',
                                      extra: {'vehicleTaskTypeData': data[index]},
                                    );
                                  },
                                  icon: const SvgIcon(SvgIcons.eye),
                                ),
                                IconButton(
                                  style: IconButton.styleFrom(
                                    foregroundColor: colorScheme.secondary,
                                    visualDensity: VisualDensity.compact,
                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  onPressed: () {
                                    context.push(
                                      '/shipment/vehicle-task-type/edit/${data[index].id}',
                                      extra: {'vehicleTaskTypeData': data[index]},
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
    final metadata = context.select<VehicleTaskTypeBloc, PageMetadata>((bloc) => bloc.state.metadata);
    final currentPage = context.select<VehicleTaskTypeBloc, int>((bloc) => bloc.state.currentPage);

    return PaginationDataTableFooter(
      totalPages: metadata.totalPages,
      currentPage: currentPage,
      onPageChanged: (page) => context.read<VehicleTaskTypeBloc>().add(VehicleTaskTypePageChanged(page: page)),
      onPreviousPage: () => context.read<VehicleTaskTypeBloc>().add(const VehicleTaskTypePreviousPage()),
      onNextPage: () => context.read<VehicleTaskTypeBloc>().add(const VehicleTaskTypeNextPage()),
    );
  }
}
