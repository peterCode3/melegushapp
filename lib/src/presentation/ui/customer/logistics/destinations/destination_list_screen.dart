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

import 'logic/destination_list_bloc.dart';

class LogisticDestinationListScreen extends StatelessWidget {
  const LogisticDestinationListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return LogisticDestinationListBloc(logisticRepository: RepositoryProvider.of(context))
          ..add(const PaginationListFetch());
      },
      child: const _LogisticDestinationListView(),
    );
  }
}

class _LogisticDestinationListView extends StatelessWidget {
  const _LogisticDestinationListView();

  @override
  Widget build(BuildContext context) {
    final localizations = context.localizations;

    return Scaffold(
      appBar: AppToolbar(title: Text(localizations.destinationsScreenTitle)),
      body: const _LogisticDestinationListContentView(),
    );
  }
}

class _LogisticDestinationListContentView extends StatefulWidget {
  const _LogisticDestinationListContentView();

  @override
  State<_LogisticDestinationListContentView> createState() => _LogisticDestinationListContentViewState();
}

class _LogisticDestinationListContentViewState extends State<_LogisticDestinationListContentView> {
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
    final data = context.select<LogisticDestinationListBloc, List<LogisticDestinationData>>((bloc) => bloc.state.data);
    final loading = context.select<LogisticDestinationListBloc, bool>((bloc) => bloc.state.loading);

    return RefreshIndicator(
      onRefresh: () async => context.read<LogisticDestinationListBloc>().add(const PaginationListRefresh()),
      child: LoadMoreListener(
        onScrollToEnd: () => context.read<LogisticDestinationListBloc>().add(const PaginationListLoadMore()),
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
                    context.read<LogisticDestinationListBloc>().add(PaginationListSearchQueryChanged(query: value));
                  },
                  onSearch: (value) {
                    context.read<LogisticDestinationListBloc>().add(PaginationListSearchQueryChanged(query: value));
                  },
                  onClear: () {
                    _searchController.clear();
                    _searchFocusNode.unfocus();
                    context.read<LogisticDestinationListBloc>().add(const PaginationListSearchQueryChanged(query: ''));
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
                    final destinationData = data[index];
                    return _DestinationItemView(data: destinationData);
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

class _DestinationItemView extends StatelessWidget {
  const _DestinationItemView({required this.data});

  final LogisticDestinationData data;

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
            Expanded(
              child: Column(
                spacing: Spacing.xSmall,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(data.country.byLocale(languageCode), style: textTheme.bodyLarge),
                  Text(data.city.byLocale(languageCode), style: TextStyle(color: colorScheme.onSurfaceVariant)),
                ],
              ),
            ),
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
