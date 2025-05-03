import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gap/gap.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/logic/pagination/pagination_event.dart';
import 'package:melegush/src/utils/utils.dart';

import 'logic/shipment_type_list_bloc.dart';

class ShipmentTypeListScreen extends StatelessWidget {
  const ShipmentTypeListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return ShipmentTypeListBloc(shipmentRepository: RepositoryProvider.of(context))
          ..add(const PaginationListFetch());
      },
      child: const _ShipmentTypeListView(),
    );
  }
}

class _ShipmentTypeListView extends StatelessWidget {
  const _ShipmentTypeListView();

  @override
  Widget build(BuildContext context) {
    final localizations = context.localizations;

    return Scaffold(
      appBar: AppToolbar(title: Text(localizations.shipmentTypeScreenTitle)),
      body: const _ShipmentTypeListContentView(),
    );
  }
}

class _ShipmentTypeListContentView extends StatefulWidget {
  const _ShipmentTypeListContentView();

  @override
  State<_ShipmentTypeListContentView> createState() => _ShipmentTypeListContentViewState();
}

class _ShipmentTypeListContentViewState extends State<_ShipmentTypeListContentView> {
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
    final data = context.select<ShipmentTypeListBloc, List<ShipmentTypeData>>((bloc) => bloc.state.data);
    final loading = context.select<ShipmentTypeListBloc, bool>((bloc) => bloc.state.loading);

    return RefreshIndicator(
      onRefresh: () async => context.read<ShipmentTypeListBloc>().add(const PaginationListRefresh()),
      child: LoadMoreListener(
        onScrollToEnd: () => context.read<ShipmentTypeListBloc>().add(const PaginationListLoadMore()),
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
                    context.read<ShipmentTypeListBloc>().add(PaginationListSearchQueryChanged(query: value));
                  },
                  onSearch: (value) {
                    context.read<ShipmentTypeListBloc>().add(PaginationListSearchQueryChanged(query: value));
                  },
                  onClear: () {
                    _searchController.clear();
                    _searchFocusNode.unfocus();
                    context.read<ShipmentTypeListBloc>().add(const PaginationListSearchQueryChanged(query: ''));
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
                    final shipmentType = data[index];
                    return _ShipmentTypeItemView(data: shipmentType);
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

class _ShipmentTypeItemView extends StatelessWidget {
  const _ShipmentTypeItemView({required this.data});

  final ShipmentTypeData data;

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final languageCode = context.locale.languageCode;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.normal),
        child: Row(
          spacing: Spacing.small,
          children: [
            Expanded(child: Text(data.name.byLocale(languageCode), style: textTheme.bodyLarge)),
            Builder(
              builder: (context) {
                final fileUrl = data.icon?.file;

                if (fileUrl == null) {
                  return const SizedBox.shrink();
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
          ],
        ),
      ),
    );
  }
}
