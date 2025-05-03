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

import 'logic/vehicle_task_type_list_bloc.dart';

class VehicleTaskTypeListScreen extends StatelessWidget {
  const VehicleTaskTypeListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return VehicleTaskTypeListBloc(shipmentRepository: RepositoryProvider.of(context))
          ..add(const PaginationListFetch());
      },
      child: const _VehicleTaskTypeListView(),
    );
  }
}

class _VehicleTaskTypeListView extends StatelessWidget {
  const _VehicleTaskTypeListView();

  @override
  Widget build(BuildContext context) {
    final localizations = context.localizations;

    return Scaffold(
      appBar: AppToolbar(title: Text(localizations.vehicleTaskTypeScreenTitle)),
      body: const _VehicleTaskTypeListContentView(),
    );
  }
}

class _VehicleTaskTypeListContentView extends StatefulWidget {
  const _VehicleTaskTypeListContentView();

  @override
  State<_VehicleTaskTypeListContentView> createState() => _VehicleTaskTypeListContentViewState();
}

class _VehicleTaskTypeListContentViewState extends State<_VehicleTaskTypeListContentView> {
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
    final data = context.select<VehicleTaskTypeListBloc, List<VehicleTaskTypeData>>((bloc) => bloc.state.data);
    final loading = context.select<VehicleTaskTypeListBloc, bool>((bloc) => bloc.state.loading);

    return RefreshIndicator(
      onRefresh: () async => context.read<VehicleTaskTypeListBloc>().add(const PaginationListRefresh()),
      child: LoadMoreListener(
        onScrollToEnd: () => context.read<VehicleTaskTypeListBloc>().add(const PaginationListLoadMore()),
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
                    context.read<VehicleTaskTypeListBloc>().add(PaginationListSearchQueryChanged(query: value));
                  },
                  onSearch: (value) {
                    context.read<VehicleTaskTypeListBloc>().add(PaginationListSearchQueryChanged(query: value));
                  },
                  onClear: () {
                    _searchController.clear();
                    _searchFocusNode.unfocus();
                    context.read<VehicleTaskTypeListBloc>().add(const PaginationListSearchQueryChanged(query: ''));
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
                    final taskTypeData = data[index];
                    return _VehicleTaskTypeItemView(data: taskTypeData);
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

class _VehicleTaskTypeItemView extends StatelessWidget {
  const _VehicleTaskTypeItemView({required this.data});

  final VehicleTaskTypeData data;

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
