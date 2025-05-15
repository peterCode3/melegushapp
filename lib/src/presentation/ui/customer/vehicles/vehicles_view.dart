import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

import 'logic/vehicle_list_bloc.dart';
import 'logic/vehicle_list_event.dart';
import 'logic/vehicle_list_state.dart';
import 'widgets/vehicles_filter_sheet.dart';

class CustomerVehiclesView extends StatelessWidget {
  const CustomerVehiclesView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return LogisticVehicleListBloc(logisticRepository: RepositoryProvider.of(context))
          ..add(const LogisticVehicleListFetch())
          ..add(const LogisticVehicleListFetchFilter());
      },
      child: const _VehicleListView(),
    );
  }
}

class _VehicleListView extends StatelessWidget {
  const _VehicleListView();

  Future<void> _showFilterSheet(BuildContext context) async {
    final state = context.read<LogisticVehicleListBloc>().state;

    final result = await showCommonBottomSheet<CustomerLogisticVehiclesFilter>(
      context: context,
      isScrollControlled: false,
      builder: (context) {
        return CustomerLogisticVehiclesFilterSheet(
          filter: state.filter,
          filterData: state.filterData.data,
          hasFilter: state.filter != const CustomerLogisticVehiclesFilter(),
        );
      },
    );
    if (result != null && context.mounted) {
      context.read<LogisticVehicleListBloc>().add(LogisticVehicleListFilterChanged(filter: result));
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = context.localizations;

    return Scaffold(
      appBar: AppToolbar(
        title: Text(localizations.vehicleListScreenTitle),
        actions: [
          Builder(
            builder: (context) {
              bool hasFilters = context.select<LogisticVehicleListBloc, bool>(
                (bloc) => bloc.state.filter != const CustomerLogisticVehiclesFilter(),
              );
              return Visibility(
                visible: true,
                child: FilterIconButton(isActive: hasFilters, onPressed: () => _showFilterSheet(context)),
              );
            },
          ),
        ],
      ),
      body: const _VehicleListContentView(),
    );
  }
}

class _VehicleListContentView extends StatefulWidget {
  const _VehicleListContentView();

  @override
  State<_VehicleListContentView> createState() => _VehicleListContentViewState();
}

class _VehicleListContentViewState extends State<_VehicleListContentView> {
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
    final data = context.select<LogisticVehicleListBloc, List<LogisticVehicleData>>((bloc) => bloc.state.data);
    final loading = context.select<LogisticVehicleListBloc, bool>((bloc) => bloc.state.loading);

    return Scrollbar(
      child: RefreshIndicator(
        onRefresh: () async => context.read<LogisticVehicleListBloc>().add(const LogisticVehicleListRefresh()),
        child: LoadMoreListener(
          onScrollToEnd: () => context.read<LogisticVehicleListBloc>().add(const LogisticVehicleListLoadMore()),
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
                      context.read<LogisticVehicleListBloc>().add(LogisticVehicleListSearchQueryChanged(query: value));
                    },
                    onSearch: (value) {
                      context.read<LogisticVehicleListBloc>().add(LogisticVehicleListSearchQueryChanged(query: value));
                    },
                    onClear: () {
                      _searchController.clear();
                      _searchFocusNode.unfocus();
                      context.read<LogisticVehicleListBloc>().add(
                        const LogisticVehicleListSearchQueryChanged(query: ''),
                      );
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
                      final vehicle = data[index];
                      return _VehicleItemView(data: vehicle);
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
      ),
    );
  }
}

class _VehicleItemView extends StatelessWidget {
  const _VehicleItemView({required this.data});

  final LogisticVehicleData data;

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme, :extension) = context.theme;
    final statusColor = extension<StatusColor>()!;
    final languageCode = context.locale.languageCode;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/customer/vehicle/detail/${data.id}', extra: {'vehicleData': data}),
        child: Padding(
          padding: const EdgeInsets.all(Spacing.medium),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Spacing.medium,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                spacing: Spacing.small,
                children: [
                  if (data.destination != null)
                    Row(
                      spacing: Spacing.small,
                      children: [
                        Material(
                          borderRadius: ShapeBorderRadius.extraSmall / 2,
                          clipBehavior: Clip.antiAlias,
                          child: Builder(
                            builder: (context) {
                              final fileUrl = data.destination?.icon?.file;

                              if (fileUrl == null) return const Text('-');
                              if (fileUrl.endsWith('svg')) {
                                return SvgPicture.network(fileUrl, fit: BoxFit.cover, height: 32);
                              }

                              return NetworkImageBuilder(
                                imageUrl: fileUrl,
                                fit: BoxFit.cover,
                                width: 24,
                                placeholderBuilder: (context) => const CommonShimmer(child: Material()),
                              );
                            },
                          ),
                        ),
                        Text(
                          data.destination!.country.byLocale(languageCode),
                          style: textTheme.labelMedium?.copyWith(color: colorScheme.onPrimaryContainer),
                        ),
                      ],
                    ),
                  Material(
                    shape: const StadiumBorder(),
                    color: Color.alphaBlend(statusColor.inProgress.withAlpha(50), colorScheme.surfaceContainerLowest),
                    textStyle: textTheme.labelMedium,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: Spacing.medium, vertical: Spacing.small),
                      child: Text(
                        data.status?.status?.name.byLocale(languageCode) ?? '-',
                        style: textTheme.bodySmall?.copyWith(color: statusColor.inProgress),
                      ),
                    ),
                  ),
                ],
              ),
              Row(
                spacing: Spacing.small,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  NetworkImageBuilder(
                    imageUrl: data.photos.firstOrNull?.file.file,
                    width: 120,
                    height: 96,
                    fit: BoxFit.cover,
                    borderRadius: ShapeBorderRadius.small,
                    placeholderBuilder: (context) {
                      return const SizedBox.shrink();
                    },
                  ),
                  Flexible(
                    child: Column(
                      spacing: Spacing.xSmall,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${data.manufacturer} - ${data.model}',
                          style: textTheme.titleMedium?.copyWith(color: colorScheme.primary),
                        ),
                        if (data.characteristics?.color != null)
                          Text('${data.characteristics?.color}, ${data.characteristics?.year}'),
                        if (data.customer != null)
                          Row(
                            spacing: Spacing.small,
                            children: [const SvgIcon(SvgIcons.user), Flexible(child: Text(data.customer!.fullName))],
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              Material(
                type: MaterialType.transparency,
                shape: RoundedRectangleBorder(
                  borderRadius: ShapeBorderRadius.medium,
                  side: BorderSide(color: colorScheme.primary.withAlpha(200)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(Spacing.medium),
                  child: Text(
                    'VIN NO : ${data.vin}',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: colorScheme.primary.withAlpha(200)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
