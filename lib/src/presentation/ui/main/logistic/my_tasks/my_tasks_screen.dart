import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/presentation.dart';
import 'package:melegush/src/utils/utils.dart';

import 'logic/my_tasks_bloc.dart';
import 'logic/my_tasks_event.dart';

class LogisticMyVehicleTasksScreen extends StatelessWidget {
  const LogisticMyVehicleTasksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return LogisticMyVehicleTasksBloc(logisticRepository: RepositoryProvider.of(context))
          ..add(const LogisticMyVehicleTasksFetch());
      },
      child: const _LogisticMyVehicleTasksView(),
    );
  }
}

class _LogisticMyVehicleTasksView extends StatelessWidget {
  const _LogisticMyVehicleTasksView();

  @override
  Widget build(BuildContext context) {
    final hasMetadata = context.select<LogisticMyVehicleTasksBloc, bool>((bloc) => bloc.state.metadata.totalPages > 0);

    return Scaffold(
      appBar: const AppToolbar(leading: MainDrawerButton()),
      body: const _LogisticMyVehicleTasksContentView(),
      bottomNavigationBar: hasMetadata ? const _BottomBar() : null,
    );
  }
}

class _LogisticMyVehicleTasksContentView extends StatefulWidget {
  const _LogisticMyVehicleTasksContentView();

  @override
  State<_LogisticMyVehicleTasksContentView> createState() => _LogisticMyVehicleTasksContentViewState();
}

class _LogisticMyVehicleTasksContentViewState extends State<_LogisticMyVehicleTasksContentView> {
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
    final data = context.select<LogisticMyVehicleTasksBloc, List<LogisticVehicleTaskData>>((bloc) => bloc.state.data);
    final loading = context.select<LogisticMyVehicleTasksBloc, bool>((bloc) => bloc.state.loading);
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final localizations = context.localizations;

    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: Spacing.medium),
          titleTextStyle: textTheme.titleLarge,
          title: Text(localizations.myTasksScreenTitle),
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
                        (value) => context.read<LogisticMyVehicleTasksBloc>().add(
                          LogisticMyVehicleTasksSearchQueryChanged(query: value),
                        ),
                    onSearch:
                        (value) => context.read<LogisticMyVehicleTasksBloc>().add(
                          LogisticMyVehicleTasksSearchQueryChanged(query: value),
                        ),
                    onClear: () {
                      _searchController.clear();
                      _searchFocusNode.unfocus();
                      context.read<LogisticMyVehicleTasksBloc>().add(
                        const LogisticMyVehicleTasksSearchQueryChanged(query: ' '),
                      );
                    },
                  ),
                  PaginationDataTable(
                    columns: [
                      PaginationDataColumn(label: localizations.idColumnLabel),
                      PaginationDataColumn(label: localizations.taskTypeColumnLabel),
                      PaginationDataColumn(label: localizations.vehicleColumnLabel),
                      PaginationDataColumn(label: localizations.noteColumnLabel),
                      PaginationDataColumn(label: localizations.statusColumnLabel),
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
                          PaginationDataCell(label: data[index].status.value),
                          PaginationDataCell(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ViewIconButton(
                                  onPressed: () {
                                    context.push(
                                      '/logistic/my-vehicle-task/view/${data[index].id}',
                                      extra: {'myTaskData': data[index]},
                                    );
                                  },
                                ),
                                EditIconButton(onPressed: () {}),
                                DeleteIconButton(onPressed: () {}),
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
    final metadata = context.select<LogisticMyVehicleTasksBloc, PageMetadata>((bloc) => bloc.state.metadata);
    final currentPage = context.select<LogisticMyVehicleTasksBloc, int>((bloc) => bloc.state.currentPage);

    return PaginationDataTableFooter(
      totalPages: metadata.totalPages,
      currentPage: currentPage,
      onPageChanged: (page) {
        context.read<LogisticMyVehicleTasksBloc>().add(LogisticsMyVehicleTasksPageChanged(page: page));
      },
      onPreviousPage: () {
        context.read<LogisticMyVehicleTasksBloc>().add(const LogisticsMyVehicleTasksPreviousPage());
      },
      onNextPage: () {
        context.read<LogisticMyVehicleTasksBloc>().add(const LogisticsMyVehicleTasksNextPage());
      },
    );
  }
}
