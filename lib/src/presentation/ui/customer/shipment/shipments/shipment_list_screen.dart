import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/logic/pagination/pagination_event.dart';
import 'package:melegush/src/presentation/ui/vehicle_list/vehicle_list_sheet.dart';
import 'package:melegush/src/utils/utils.dart';

import 'logic/shipment_list_bloc.dart';

class ShipmentListScreen extends StatelessWidget {
  const ShipmentListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return ShipmentListBloc(shipmentRepository: RepositoryProvider.of(context))..add(const PaginationListFetch());
      },
      child: const _ShipmentListView(),
    );
  }
}

class _ShipmentListView extends StatelessWidget {
  const _ShipmentListView();

  @override
  Widget build(BuildContext context) {
    final localizations = context.localizations;

    return Scaffold(
      appBar: AppToolbar(title: Text(localizations.shipmentScreenTitle)),
      body: const _ShipmentListContentView(),
    );
  }
}

class _ShipmentListContentView extends StatefulWidget {
  const _ShipmentListContentView();

  @override
  State<_ShipmentListContentView> createState() => _ShipmentListContentViewState();
}

class _ShipmentListContentViewState extends State<_ShipmentListContentView> {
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
    final localizations = context.localizations;
    final mediaQueryPadding = context.mediaQueryPadding;
    final data = context.select<ShipmentListBloc, List<ShipmentData>>((bloc) => bloc.state.data);
    final loading = context.select<ShipmentListBloc, bool>((bloc) => bloc.state.loading);

    return RefreshIndicator(
      onRefresh: () async => context.read<ShipmentListBloc>().add(const PaginationListRefresh()),
      child: LoadMoreListener(
        onScrollToEnd: () => context.read<ShipmentListBloc>().add(const PaginationListLoadMore()),
        child: CustomScrollView(
          slivers: [
            SliverSafeArea(
              top: false,
              bottom: false,
              minimum: const EdgeInsets.all(Spacing.medium),
              sliver: SliverToBoxAdapter(
                child: SearchInputField(
                  controller: _searchController,
                  focusNode: _searchFocusNode,
                  hintText: localizations.searchFieldHint,
                  onChanged: (value) {
                    context.read<ShipmentListBloc>().add(PaginationListSearchQueryChanged(query: value));
                  },
                  onSearch: (value) {
                    context.read<ShipmentListBloc>().add(PaginationListSearchQueryChanged(query: value));
                  },
                  onClear: () {
                    _searchController.clear();
                    _searchFocusNode.unfocus();
                    context.read<ShipmentListBloc>().add(const PaginationListSearchQueryChanged(query: ''));
                  },
                ),
              ),
            ),
            if (data.isNotEmpty)
              SliverSafeArea(
                top: false,
                bottom: false,
                minimum: const EdgeInsets.symmetric(horizontal: Spacing.medium),
                sliver: SliverList.separated(
                  itemCount: data.length,
                  separatorBuilder: (context, index) {
                    return const Gap(Spacing.medium);
                  },
                  itemBuilder: (context, index) {
                    final shipment = data[index];
                    return _ShipmentItemView(data: shipment);
                  },
                ),
              )
            else if (!loading)
              SliverSafeArea(
                top: false,
                bottom: false,
                minimum: const EdgeInsets.all(Spacing.normal),
                sliver: SliverToBoxAdapter(child: EmptyDataView(title: context.localizations.noDataFoundMessage)),
              ),
            if (loading)
              const SliverSafeArea(
                top: false,
                bottom: false,
                minimum: EdgeInsets.all(Spacing.normal),
                sliver: SliverToBoxAdapter(child: LoadingIndicator()),
              ),
            SliverGap(mediaQueryPadding.bottom + Spacing.medium),
          ],
        ),
      ),
    );
  }
}

class _ShipmentItemView extends StatelessWidget {
  const _ShipmentItemView({required this.data});

  final ShipmentData data;

  Future<void> _showVehicles(BuildContext context) async {
    await showCommonBottomSheet<bool>(
      context: context,
      builder: (context) => VehicleListSheet(vehicles: data.vehicles.map((e) => e.vehicle).toList(growable: false)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = context.localizations;
    final languageCode = context.locale.languageCode;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.normal),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Spacing.small,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Spacing.small,
              children: [
                Expanded(
                  child: _InfoTile(
                    label: localizations.shipmentTypeColumnLabel,
                    value: data.shipmentType.name.byLocale(languageCode),
                  ),
                ),
                Expanded(
                  child: _InfoTile(label: localizations.transportCompanyColumnLabel, value: data.company?.name ?? '-'),
                ),
              ],
            ),
            _InfoTile(
              onTap: () => _showVehicles(context),
              label: localizations.vehiclesColumnLabel,
              value: localizations.vehiclesCountLabel(data.vehicles.length),
            ),
            _InfoTile(
              label: localizations.dateAndTimeColumnLabel,
              value: data.datetime.toLocalString(AppConstants.localDateTimeFormat),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Spacing.normal,
              children: [
                _InfoTile(
                  label: localizations.completedColumnLabel,
                  value: data.completed ? localizations.yesLabel : localizations.noLabel,
                ),
                if (data.completed && data.completeDatetime != null)
                  Expanded(
                    child: _InfoTile(
                      label: localizations.dateAndTimeColumnLabel,
                      value: data.completeDatetime!.toLocalString(AppConstants.localDateTimeFormat),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({required this.label, required this.value, this.onTap});

  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;

    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: textTheme.labelMedium?.copyWith(color: colorScheme.onSurfaceVariant)),
          Text(value),
        ],
      ),
    );
  }
}
