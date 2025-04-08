import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/presentation.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/presentation/ui/shipment/shipments/logic/shipment_bloc.dart';
import 'package:melegush/src/presentation/ui/shipment/shipments/logic/shipment_event.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

class ShipmentsScreen extends StatelessWidget {
  const ShipmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return ShipmentsBloc(shipmentRepository: RepositoryProvider.of(context))..add(const ShipmentFetch());
      },
      child: const _ShipmentsView(),
    );
  }
}

class _ShipmentsView extends StatelessWidget {
  const _ShipmentsView();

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

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme, :extension) = context.theme;
    final statusColor = extension<StatusColor>()!;
    final data = context.select<ShipmentsBloc, List<ShipmentData>>((bloc) => bloc.state.data);
    final loading = context.select<ShipmentsBloc, bool>((bloc) => bloc.state.loading);
    final localizations = context.localizations;

    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: Spacing.medium),
          titleTextStyle: textTheme.titleLarge,
          title: Text(localizations.shipmentScreenTitle),
          trailing: AddButton(onPressed: () => context.push('/logistic/vehicle/create')),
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
                      const PaginationDataColumn(label: 'Id'),
                      const PaginationDataColumn(label: 'Shipment Type'),
                      const PaginationDataColumn(label: 'Transport Company'),
                      const PaginationDataColumn(label: 'Date and Time'),
                      const PaginationDataColumn(label: 'Completed'),
                      const PaginationDataColumn(label: 'Actions'),
                    ],
                    rows: List.generate(data.length, (index) {
                      return PaginationDataRow(
                        children: [
                          PaginationDataCell(child: Text(data[index].id.toString(), style: textTheme.titleSmall)),
                          PaginationDataCell(label: data[index].shipmentType.name.defaultValue),
                          PaginationDataCell(label: data[index].company?.name),
                          PaginationDataCell(
                            label: data[index].datetime.toLocalString(AppConstants.localDateTimeFormat),
                          ),
                          PaginationDataCell(
                            child: Center(
                              child: CircleAvatar(
                                radius: 12,
                                backgroundColor: data[index].completed ? statusColor.success : statusColor.inProgress,
                                foregroundColor: Colors.white,
                                child: SvgIcon(data[index].completed ? SvgIcons.check : SvgIcons.close, size: 16),
                              ),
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
                                      '/shipment/shipment/view/${data[index].id}',
                                      extra: {'shipmentData': data[index]},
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
                                      '/shipment/shipment/edit/${data[index].id}',
                                      extra: {'shipmentData': data[index]},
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
