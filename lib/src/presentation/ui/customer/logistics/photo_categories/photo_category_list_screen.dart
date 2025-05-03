import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/logic/pagination/pagination_event.dart';
import 'package:melegush/src/utils/utils.dart';

import 'logic/photo_category_list_bloc.dart';

class LogisticPhotoCategoryListScreen extends StatelessWidget {
  const LogisticPhotoCategoryListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return LogisticPhotoCategoryListBloc(logisticRepository: RepositoryProvider.of(context))
          ..add(const PaginationListFetch());
      },
      child: const _LogisticPhotoCategoryListView(),
    );
  }
}

class _LogisticPhotoCategoryListView extends StatelessWidget {
  const _LogisticPhotoCategoryListView();

  @override
  Widget build(BuildContext context) {
    final localizations = context.localizations;

    return Scaffold(
      appBar: AppToolbar(title: Text(localizations.photoCategoriesScreenTitle)),
      body: const _LogisticPhotoCategoryListContentView(),
    );
  }
}

class _LogisticPhotoCategoryListContentView extends StatefulWidget {
  const _LogisticPhotoCategoryListContentView();

  @override
  State<_LogisticPhotoCategoryListContentView> createState() => _LogisticPhotoCategoryListContentViewState();
}

class _LogisticPhotoCategoryListContentViewState extends State<_LogisticPhotoCategoryListContentView> {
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
    final data = context.select<LogisticPhotoCategoryListBloc, List<LogisticPhotoCategoryData>>(
      (bloc) => bloc.state.data,
    );
    final loading = context.select<LogisticPhotoCategoryListBloc, bool>((bloc) => bloc.state.loading);

    return RefreshIndicator(
      onRefresh: () async => context.read<LogisticPhotoCategoryListBloc>().add(const PaginationListRefresh()),
      child: LoadMoreListener(
        onScrollToEnd: () => context.read<LogisticPhotoCategoryListBloc>().add(const PaginationListLoadMore()),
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
                    context.read<LogisticPhotoCategoryListBloc>().add(PaginationListSearchQueryChanged(query: value));
                  },
                  onSearch: (value) {
                    context.read<LogisticPhotoCategoryListBloc>().add(PaginationListSearchQueryChanged(query: value));
                  },
                  onClear: () {
                    _searchController.clear();
                    _searchFocusNode.unfocus();
                    context.read<LogisticPhotoCategoryListBloc>().add(
                      const PaginationListSearchQueryChanged(query: ''),
                    );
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

  final LogisticPhotoCategoryData data;

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final languageCode = context.locale.languageCode;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.normal),
        child: Text(data.name.byLocale(languageCode), style: textTheme.bodyLarge),
      ),
    );
  }
}
