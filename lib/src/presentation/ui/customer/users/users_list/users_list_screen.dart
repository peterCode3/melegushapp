import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/logic/pagination/pagination_event.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/utils.dart';

import 'logic/users_list_bloc.dart';

class UsersListScreen extends StatelessWidget {
  const UsersListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return UsersListBloc(userRepository: RepositoryProvider.of(context))..add(const PaginationListFetch());
      },
      child: const _UsersListView(),
    );
  }
}

class _UsersListView extends StatelessWidget {
  const _UsersListView();

  @override
  Widget build(BuildContext context) {
    final localizations = context.localizations;

    return Scaffold(
      appBar: AppToolbar(title: Text(localizations.usersScreenTitle)),
      body: const _UsersListContentView(),
    );
  }
}

class _UsersListContentView extends StatefulWidget {
  const _UsersListContentView();

  @override
  State<_UsersListContentView> createState() => _UsersListContentViewState();
}

class _UsersListContentViewState extends State<_UsersListContentView> {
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
    final data = context.select<UsersListBloc, List<UserData>>((bloc) => bloc.state.data);
    final loading = context.select<UsersListBloc, bool>((bloc) => bloc.state.loading);

    return RefreshIndicator(
      onRefresh: () async => context.read<UsersListBloc>().add(const PaginationListRefresh()),
      child: LoadMoreListener(
        onScrollToEnd: () => context.read<UsersListBloc>().add(const PaginationListLoadMore()),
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
                    context.read<UsersListBloc>().add(PaginationListSearchQueryChanged(query: value));
                  },
                  onSearch: (value) {
                    context.read<UsersListBloc>().add(PaginationListSearchQueryChanged(query: value));
                  },
                  onClear: () {
                    _searchController.clear();
                    _searchFocusNode.unfocus();
                    context.read<UsersListBloc>().add(const PaginationListSearchQueryChanged(query: ''));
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
                    final userData = data[index];
                    return _UserItemView(data: userData);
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

class _UserItemView extends StatelessWidget {
  const _UserItemView({required this.data});

  final UserData data;

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme, :extension) = context.theme;
    final statusColor = extension<StatusColor>()!;
    final localizations = context.localizations;

    List<Widget> statusWidgets = [
      if (data.isSuperuser)
        Material(
          shape: const StadiumBorder(),
          color: colorScheme.primary,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Spacing.medium, vertical: Spacing.small),
            child: Text(
              localizations.superuserLabel,
              style: textTheme.labelLarge?.copyWith(color: colorScheme.onPrimary),
            ),
          ),
        )
      else if (data.isStaff)
        Material(
          shape: const StadiumBorder(),
          color: colorScheme.primary,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Spacing.medium, vertical: Spacing.small),
            child: Text(
              localizations.staffMemberLabel,
              style: textTheme.labelLarge?.copyWith(color: colorScheme.onPrimary),
            ),
          ),
        ),
      if (!data.isActive)
        Material(
          shape: const StadiumBorder(),
          color: statusColor.inProgress,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Spacing.medium, vertical: Spacing.small),
            child: Text(localizations.notActiveStatusLabel, style: textTheme.labelLarge?.copyWith(color: Colors.white)),
          ),
        ),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.normal),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: Spacing.medium,
          children: [
            OtherUserAvatarView(avatarUrl: data.avatar?.file, name: data.firstName),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: Spacing.small,
                children: [
                  Column(
                    spacing: Spacing.xSmall,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(data.fullName, style: textTheme.bodyLarge),
                      Text(data.username, style: TextStyle(color: colorScheme.onSurfaceVariant)),
                      Text(data.email, style: TextStyle(color: colorScheme.onSurfaceVariant)),
                    ],
                  ),
                  if (statusWidgets.isNotEmpty)
                    Wrap(
                      alignment: WrapAlignment.start,
                      runAlignment: WrapAlignment.start,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: Spacing.small,
                      runSpacing: Spacing.small,
                      children: statusWidgets,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
