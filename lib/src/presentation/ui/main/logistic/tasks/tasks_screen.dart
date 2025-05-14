import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/presentation.dart';
import 'package:melegush/src/utils/utils.dart';

import 'logic/tasks_bloc.dart';
import 'logic/tasks_event.dart';

class LogisticVehicleTasksScreen extends StatelessWidget {
  const LogisticVehicleTasksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return LogisticTasksBloc(logisticRepository: RepositoryProvider.of(context))..add(const LogisticTasksFetch());
      },
      child: const _LogisticTasksView(),
    );
  }
}

class _LogisticTasksView extends StatelessWidget {
  const _LogisticTasksView();

  @override
  Widget build(BuildContext context) {
    final hasMetadata = context.select<LogisticTasksBloc, bool>((bloc) => bloc.state.metadata.totalPages > 0);

    return Scaffold(
      appBar: const AppToolbar(leading: MainDrawerButton()),
      body: const _LogisticTasksContentView(),
      bottomNavigationBar: hasMetadata ? const _BottomBar() : null,
    );
  }
}

class _LogisticTasksContentView extends StatefulWidget {
  const _LogisticTasksContentView();

  @override
  State<_LogisticTasksContentView> createState() => _LogisticTasksContentViewState();
}

class _LogisticTasksContentViewState extends State<_LogisticTasksContentView> {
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
    final data = context.select<LogisticTasksBloc, List<LogisticVehicleTaskData>>((bloc) => bloc.state.data);
    final loading = context.select<LogisticTasksBloc, bool>((bloc) => bloc.state.loading);
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final localizations = context.localizations;

    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: Spacing.medium),
          titleTextStyle: textTheme.titleLarge,
          title: Text(localizations.tasksScreenTitle),
        ),
        Expanded(
          child: SingleChildScrollView(
            child: SafeArea(
              top: false,
              bottom: false,
              minimum: const EdgeInsets.all(Spacing.medium),
              child: Column(
                spacing: Spacing.medium,
                children: [
                  SearchInputField(
                    controller: _searchController,
                    focusNode: _searchFocusNode,
                    hintText: localizations.searchFieldHint,
                    onChanged:
                        (value) => context.read<LogisticTasksBloc>().add(LogisticTasksSearchQueryChanged(query: value)),
                    onSearch:
                        (value) => context.read<LogisticTasksBloc>().add(LogisticTasksSearchQueryChanged(query: value)),
                    onClear: () {
                      _searchController.clear();
                      _searchFocusNode.unfocus();
                      context.read<LogisticTasksBloc>().add(const LogisticTasksSearchQueryChanged(query: ' '));
                    },
                  ),
                  PaginationDataTable(
                    columns: [
                      PaginationDataColumn(label: localizations.idColumnLabel),
                      PaginationDataColumn(label: localizations.taskTypeColumnLabel),
                      PaginationDataColumn(label: localizations.vehicleColumnLabel),
                      PaginationDataColumn(label: localizations.noteColumnLabel),
                      PaginationDataColumn(label: localizations.actionsColumnLabel),
                    ],
                    rows: List.generate(data.length, (index) {
                      return PaginationDataRow(
                        children: [
                          PaginationDataCell(child: Text(data[index].id.toString())),
                          PaginationDataCell(label: data[index].taskType.name),
                          PaginationDataCell(
                            label: '${data[index].vehicle.manufacturer} - ${data[index].vehicle.model}',
                          ),
                          PaginationDataCell(label: data[index].note),
                          PaginationDataCell(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ViewIconButton(
                                  onPressed: () {
                                    context.push(
                                      '/logistic/vehicle-task/view/${data[index].id}',
                                      extra: {'taskData': data[index]},
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    }),
                    loading: loading,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar();

  @override
  Widget build(BuildContext context) {
    final metadata = context.select<LogisticTasksBloc, PageMetadata>((bloc) => bloc.state.metadata);
    final currentPage = context.select<LogisticTasksBloc, int>((bloc) => bloc.state.currentPage);

    return PaginationDataTableFooter(
      totalPages: metadata.totalPages,
      currentPage: currentPage,
      onPageChanged: (page) {
        context.read<LogisticTasksBloc>().add(LogisticsTasksPageChanged(page: page));
      },
      onPreviousPage: () {
        context.read<LogisticTasksBloc>().add(const LogisticsTasksPreviousPage());
      },
      onNextPage: () {
        context.read<LogisticTasksBloc>().add(const LogisticsTasksNextPage());
      },
    );
  }
}
