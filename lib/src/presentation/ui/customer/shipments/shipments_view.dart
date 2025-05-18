import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/logic/pagination/pagination_event.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

import 'logic/shipment_list_bloc.dart';

class CustomerShipmentsView extends StatelessWidget {
  const CustomerShipmentsView({super.key});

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
      appBar: AppToolbar(title: Text(localizations.shipmentListScreenTitle)),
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
    final data = context.select<ShipmentListBloc, List<CustomerShipmentData>>((bloc) => bloc.state.data);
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
              minimum: const EdgeInsets.all(Spacing.normal),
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
                minimum: const EdgeInsets.symmetric(horizontal: Spacing.normal),
                sliver: SliverList.separated(
                  itemCount: data.length,
                  separatorBuilder: (context, index) => const Gap(Spacing.normal),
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
            SliverGap(mediaQueryPadding.bottom + Spacing.normal),
          ],
        ),
      ),
    );
  }
}

class _ShipmentItemView extends StatelessWidget {
  const _ShipmentItemView({required this.data});

  final CustomerShipmentData data;

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme, :extension) = context.theme;
    final statusColor = extension<StatusColor>()!;
    final languageCode = context.locale.languageCode;
    final localizations = context.localizations;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/customer/shipment/detail/${data.id}'),
        child: Padding(
          padding: const EdgeInsets.all(Spacing.medium),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Spacing.medium,
            children: [
              Row(
                spacing: Spacing.small,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      spacing: Spacing.xSmall,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${localizations.idColumnLabel}: ${data.id}',
                          style: textTheme.bodySmall?.copyWith(fontFeatures: [const FontFeature.tabularFigures()]),
                        ),
                        Text(
                          data.shipmentType.name.byLocale(languageCode),
                          style: textTheme.titleMedium?.copyWith(color: colorScheme.primary),
                        ),
                        Text(
                          data.company?.name ?? '-',
                          style: textTheme.bodySmall?.copyWith(color: colorScheme.primary),
                        ),
                      ],
                    ),
                  ),
                  Material(
                    shape: const StadiumBorder(),
                    color: Color.alphaBlend(
                      (data.completed ? statusColor.success : statusColor.inProgress).withAlpha(50),
                      colorScheme.surfaceContainerLowest,
                    ),
                    textStyle: textTheme.labelMedium,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: Spacing.medium, vertical: Spacing.small),
                      child: Text(
                        data.completed ? localizations.completedStatusLabel : localizations.inProgressStatusLabel,
                        style: TextStyle(color: data.completed ? statusColor.success : statusColor.inProgress),
                      ),
                    ),
                  ),
                ],
              ),
              Row(
                spacing: Spacing.small,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Wrap(
                      spacing: Spacing.medium,
                      runSpacing: Spacing.medium,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: ShapeBorderRadius.small,
                            border: Border.all(color: colorScheme.outline),
                          ),
                          padding: const EdgeInsets.all(Spacing.small),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            spacing: Spacing.xSmall,
                            children: [
                              SvgIcon(SvgIcons.calendar, size: 16, color: colorScheme.onSurfaceVariant),
                              Text(
                                data.datetime.toLocalString(AppConstants.localDateFormat),
                                style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: ShapeBorderRadius.small,
                            border: Border.all(color: colorScheme.outline),
                          ),
                          padding: const EdgeInsets.all(Spacing.small),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            spacing: Spacing.xSmall,
                            children: [
                              SvgIcon(SvgIcons.clock, size: 16, color: colorScheme.onSurfaceVariant),
                              Text(
                                data.datetime.toLocalString(AppConstants.localTimeFormat),
                                style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  SvgIcon(SvgIcons.arrowNext, color: colorScheme.primary),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
