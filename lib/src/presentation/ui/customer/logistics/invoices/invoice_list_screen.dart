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

import 'logic/invoice_list_bloc.dart';

class LogisticInvoiceListScreen extends StatelessWidget {
  const LogisticInvoiceListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return LogisticInvoiceListBloc(logisticRepository: RepositoryProvider.of(context))
          ..add(const PaginationListFetch());
      },
      child: const _LogisticInvoiceListView(),
    );
  }
}

class _LogisticInvoiceListView extends StatelessWidget {
  const _LogisticInvoiceListView();

  @override
  Widget build(BuildContext context) {
    final localizations = context.localizations;

    return Scaffold(
      appBar: AppToolbar(title: Text(localizations.customerInvoicesScreenTitle)),
      body: const _LogisticInvoiceListContentView(),
    );
  }
}

class _LogisticInvoiceListContentView extends StatefulWidget {
  const _LogisticInvoiceListContentView();

  @override
  State<_LogisticInvoiceListContentView> createState() => _LogisticInvoiceListContentViewState();
}

class _LogisticInvoiceListContentViewState extends State<_LogisticInvoiceListContentView> {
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
    final data = context.select<LogisticInvoiceListBloc, List<LogisticInvoiceData>>((bloc) => bloc.state.data);
    final loading = context.select<LogisticInvoiceListBloc, bool>((bloc) => bloc.state.loading);

    return RefreshIndicator(
      onRefresh: () async => context.read<LogisticInvoiceListBloc>().add(const PaginationListRefresh()),
      child: LoadMoreListener(
        onScrollToEnd: () => context.read<LogisticInvoiceListBloc>().add(const PaginationListLoadMore()),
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
                    context.read<LogisticInvoiceListBloc>().add(PaginationListSearchQueryChanged(query: value));
                  },
                  onSearch: (value) {
                    context.read<LogisticInvoiceListBloc>().add(PaginationListSearchQueryChanged(query: value));
                  },
                  onClear: () {
                    _searchController.clear();
                    _searchFocusNode.unfocus();
                    context.read<LogisticInvoiceListBloc>().add(const PaginationListSearchQueryChanged(query: ''));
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
                    final photoCategory = data[index];
                    return _PhotoCategoryItemView(data: photoCategory);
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

class _PhotoCategoryItemView extends StatelessWidget {
  const _PhotoCategoryItemView({required this.data});

  final LogisticInvoiceData data;

  Future<void> _showVehicles(BuildContext context) async {
    await showCommonBottomSheet<bool>(
      context: context,
      builder: (context) => VehicleListSheet(vehicles: data.vehicles.map((e) => e.vehicle).toList(growable: false)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final languageCode = context.locale.languageCode;
    final localizations = context.localizations;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.normal),
        child: Column(
          spacing: Spacing.medium,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(data.name, style: textTheme.bodyLarge),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Spacing.small,
              children: [
                Expanded(
                  child: _InfoTile(
                    onTap: () => _showVehicles(context),
                    label: localizations.vehiclesColumnLabel,
                    value: localizations.vehiclesCountLabel(data.vehicles.length),
                  ),
                ),
                Expanded(
                  child: _InfoTile(
                    label: localizations.dateAndTimeColumnLabel,
                    value: data.datetime.toLocalString(AppConstants.localDateTimeFormat),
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
