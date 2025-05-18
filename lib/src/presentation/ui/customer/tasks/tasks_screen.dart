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

import 'logic/tasks_list_bloc.dart';

class CustomerTasksScreen extends StatelessWidget {
  const CustomerTasksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return LogisticTasksListBloc(logisticRepository: RepositoryProvider.of(context))
          ..add(const PaginationListFetch());
      },
      child: const _TaskListView(),
    );
  }
}

class _TaskListView extends StatelessWidget {
  const _TaskListView();

  @override
  Widget build(BuildContext context) {
    final localizations = context.localizations;

    return Scaffold(
      appBar: AppToolbar(title: Text(localizations.myTasksScreenTitle)),
      body: const _TaskListContentView(),
    );
  }
}

class _TaskListContentView extends StatefulWidget {
  const _TaskListContentView();

  @override
  State<_TaskListContentView> createState() => _TaskListContentViewState();
}

class _TaskListContentViewState extends State<_TaskListContentView> {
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
    final data = context.select<LogisticTasksListBloc, List<LogisticVehicleTaskData>>((bloc) => bloc.state.data);
    final loading = context.select<LogisticTasksListBloc, bool>((bloc) => bloc.state.loading);

    return Scrollbar(
      child: RefreshIndicator(
        onRefresh: () async => context.read<LogisticTasksListBloc>().add(const PaginationListRefresh()),
        child: LoadMoreListener(
          onScrollToEnd: () => context.read<LogisticTasksListBloc>().add(const PaginationListLoadMore()),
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
                      context.read<LogisticTasksListBloc>().add(PaginationListSearchQueryChanged(query: value));
                    },
                    onSearch: (value) {
                      context.read<LogisticTasksListBloc>().add(PaginationListSearchQueryChanged(query: value));
                    },
                    onClear: () {
                      _searchController.clear();
                      _searchFocusNode.unfocus();
                      context.read<LogisticTasksListBloc>().add(const PaginationListSearchQueryChanged(query: ''));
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
                      final task = data[index];
                      return _TaskItemView(data: task);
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

class _TaskItemView extends StatelessWidget {
  const _TaskItemView({required this.data});

  final LogisticVehicleTaskData data;

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme, :extension) = context.theme;
    final statusColor = extension<StatusColor>()!;
    final localizations = context.localizations;

    final statusLabel = switch (data.status) {
      LogisticTaskStatus.pending => localizations.taskStatusPending,
      LogisticTaskStatus.inProcess => localizations.taskStatusInProcess,
      LogisticTaskStatus.cancelled => localizations.taskStatusCancelled,
      LogisticTaskStatus.completed => localizations.Completed,
    };

    final effectiveStatusColor = switch (data.status) {
      LogisticTaskStatus.pending => statusColor.pending,
      LogisticTaskStatus.inProcess => statusColor.inProgress,
      LogisticTaskStatus.cancelled => statusColor.warning,
      LogisticTaskStatus.completed => statusColor.success,
    };
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.go('/customer/tasks/detail/${data.id}'),
        child: Padding(
          padding: const EdgeInsets.all(Spacing.medium),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Spacing.small,
            children: [
              Row(
                spacing: Spacing.small,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Material(
                    color: statusColor.pending.withAlpha(50),
                    borderRadius: ShapeBorderRadius.small,
                    child: Padding(
                      padding: const EdgeInsets.all(Spacing.small),
                      child: SvgIcon(SvgIcons.task, color: statusColor.pending),
                    ),
                  ),
                  Material(
                    shape: const StadiumBorder(),
                    color: Color.alphaBlend(effectiveStatusColor.withAlpha(50), colorScheme.surfaceContainerLowest),
                    textStyle: textTheme.labelMedium,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: Spacing.medium, vertical: Spacing.small),
                      child: Text(statusLabel, style: TextStyle(color: effectiveStatusColor)),
                    ),
                  ),
                ],
              ),

              Column(
                spacing: Spacing.xSmall,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${data.vehicle.manufacturer} - ${data.vehicle.model}',
                    style: textTheme.titleMedium?.copyWith(color: colorScheme.primary),
                  ),
                  Text(data.taskType.name, style: textTheme.bodySmall),
                ],
              ),

              if (data.note.isNotEmpty)
                Text(data.note, style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant)),

              if (data.createdAt != null)
                Wrap(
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
                            data.createdAt!.toLocalString(AppConstants.localDateFormat),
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
                            data.createdAt!.toLocalString(AppConstants.localTimeFormat),
                            style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                          ),
                        ],
                      ),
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
