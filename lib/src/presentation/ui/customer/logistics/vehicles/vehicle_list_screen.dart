import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/logic/pagination/pagination_event.dart';
import 'package:melegush/src/utils/utils.dart';

import 'logic/vehicle_list_bloc.dart';

class LogisticVehicleListScreen extends StatelessWidget {
  const LogisticVehicleListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return LogisticVehicleListBloc(logisticRepository: RepositoryProvider.of(context))
          ..add(const PaginationListFetch());
      },
      child: const _LogisticVehicleListView(),
    );
  }
}

class _LogisticVehicleListView extends StatelessWidget {
  const _LogisticVehicleListView();

  @override
  Widget build(BuildContext context) {
    final localizations = context.localizations;

    return Scaffold(
      appBar: AppToolbar(title: Text(localizations.vehiclesScreenTitle)),
      body: const _LogisticVehicleListContentView(),
    );
  }
}

class _LogisticVehicleListContentView extends StatefulWidget {
  const _LogisticVehicleListContentView();

  @override
  State<_LogisticVehicleListContentView> createState() => _LogisticVehicleListContentViewState();
}

class _LogisticVehicleListContentViewState extends State<_LogisticVehicleListContentView> {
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

    return RefreshIndicator(
      onRefresh: () async => context.read<LogisticVehicleListBloc>().add(const PaginationListRefresh()),
      child: LoadMoreListener(
        onScrollToEnd: () => context.read<LogisticVehicleListBloc>().add(const PaginationListLoadMore()),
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
                    context.read<LogisticVehicleListBloc>().add(PaginationListSearchQueryChanged(query: value));
                  },
                  onSearch: (value) {
                    context.read<LogisticVehicleListBloc>().add(PaginationListSearchQueryChanged(query: value));
                  },
                  onClear: () {
                    _searchController.clear();
                    _searchFocusNode.unfocus();
                    context.read<LogisticVehicleListBloc>().add(const PaginationListSearchQueryChanged(query: ''));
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
                    final vehicleData = data[index];
                    return _VehicleItemView(data: vehicleData);
                  },
                ),
              )
            else
              if (!loading)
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

class _VehicleItemView extends StatelessWidget {
  const _VehicleItemView({required this.data});

  final LogisticVehicleData data;

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final languageCode = context.locale.languageCode;
    final localizations = context.localizations;

    return Card(
      child: InkWell(
        onTap: () {
          context.push('/customer/logistic/vehicle/view/${data.id}', extra: {'vehicle': data});
        },
        child: Padding(
          padding: const EdgeInsets.all(Spacing.normal),
          child: Column(
            spacing: Spacing.small,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                spacing: Spacing.small,
                textBaseline: TextBaseline.alphabetic,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: data.manufacturer),
                          if (data.characteristics != null) ...[
                            const TextSpan(text: ' - '),
                            TextSpan(text: data.characteristics!.color),
                          ],
                        ],
                      ),
                      style: textTheme.bodyLarge,
                    ),
                  ),
                  if (data.characteristics != null) Text(data.characteristics!.year),
                ],
              ),
              Table(
                textBaseline: TextBaseline.alphabetic,
                defaultVerticalAlignment: TableCellVerticalAlignment.baseline,
                columnWidths: {0: const FlexColumnWidth(1), 1: const FlexColumnWidth(2)},
                children: [
                  TableRow(
                    children: [
                      TableCell(
                        child: Text(localizations.vinLabel, style: TextStyle(color: colorScheme.onSurfaceVariant)),
                      ),
                      TableCell(child: Text(data.vin)),
                    ],
                  ),
                  if (data.customer != null)
                    TableRow(
                      children: [
                        TableCell(
                          child: Text(localizations.customerLabel, style: TextStyle(color: colorScheme
                              .onSurfaceVariant)),
                        ),
                        TableCell(child: Text(data.customer!.fullName)),
                      ],
                    ),
                  if (data.destination != null)
                    TableRow(
                      children: [
                        TableCell(
                          child: Text(
                            localizations.destinationsLabel,
                            style: TextStyle(color: colorScheme.onSurfaceVariant),
                          ),
                        ),
                        TableCell(
                          child: Text(
                            '${data.destination!.country.byLocale(languageCode)}, ${data.destination!.city.byLocale(
                                languageCode)}',
                          ),
                        ),
                      ],
                    ),
                  if (data.status?.status != null)
                    TableRow(
                      children: [
                        TableCell(
                          child: Text(
                            localizations.statusColumnLabel,
                            style: TextStyle(color: colorScheme.onSurfaceVariant),
                          ),
                        ),
                        TableCell(child: Text(data.status!.status!.name.byLocale(languageCode))),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
