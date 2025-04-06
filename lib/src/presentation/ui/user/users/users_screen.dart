import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/components/svg_icon.dart';
import 'package:melegush/src/presentation/presentation.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/presentation/ui/user/users/logic/users_state.dart';
import 'package:melegush/src/utils/utils.dart';

import 'logic/users_bloc.dart';
import 'logic/users_event.dart';
import 'widgets/users_filter_sheet.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  Future<void> _showFilterSheet(BuildContext context) async {
    final usersState = context.read<UsersBloc>().state;
    final filterData = usersState.filterData.data;
    if (filterData == null) return;

    final filter = context.read<UsersBloc>().state.filter;

    final result = await showCommonBottomSheet<UsersFilter>(
      context: context,
      isScrollControlled: false,
      builder: (context) {
        return UsersFilterSheet(filterData: filterData, filter: filter, hasFilter: filter != const UsersFilter());
      },
    );
    if (result != null && context.mounted) {
      context.read<UsersBloc>().add(UsersFilterChanged(filter: result));
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasMetadata = context.select<UsersBloc, bool>((bloc) => bloc.state.metadata.totalPages > 0);

    return Scaffold(
      appBar: AppToolbar(
        leading: const MainDrawerButton(),
        actions: [
          Builder(
            builder: (context) {
              bool showFilters = context.select<UsersBloc, bool>(
                (bloc) => bloc.state.filterData.data != null && bloc.state.metadata.count > 0,
              );
              bool hasFilters = context.select<UsersBloc, bool>((bloc) => bloc.state.filter != const UsersFilter());
              return Visibility(
                visible: showFilters,
                child: FilterIconButton(isActive: hasFilters, onPressed: () => _showFilterSheet(context)),
              );
            },
          ),
        ],
      ),
      body: const _UsersContentView(),
      bottomNavigationBar: hasMetadata ? const _BottomBar() : null,
    );
  }
}

class _UsersContentView extends StatefulWidget {
  const _UsersContentView();

  @override
  State<_UsersContentView> createState() => _UsersContentViewState();
}

class _UsersContentViewState extends State<_UsersContentView> {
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
    final ThemeData(:colorScheme, :textTheme, :extension) = context.theme;
    final statusColor = extension<StatusColor>()!;
    final data = context.select<UsersBloc, List<UserData>>((bloc) => bloc.state.data);
    final loading = context.select<UsersBloc, bool>((bloc) => bloc.state.loading);

    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: Spacing.medium),
          titleTextStyle: textTheme.titleLarge,
          title: const Text('Users'),
          trailing: ElevatedButton.icon(
            style: ElevatedButtonSecondaryStyle(context, visualDensity: VisualDensity.comfortable, expanded: false),
            onPressed: () => context.push('/user/user/create'),
            icon: const SvgIcon(SvgIcons.add),
            label: const Text('New User'),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            child: SafeArea(
              top: false,
              bottom: false,
              minimum: const EdgeInsets.symmetric(horizontal: Spacing.medium, vertical: Spacing.small),
              child: Column(
                spacing: Spacing.medium,
                children: [
                  SearchInputField(
                    controller: _searchController,
                    focusNode: _searchFocusNode,
                    hintText: 'Search',
                    onChanged: (value) => context.read<UsersBloc>().add(UsersSearchQueryChanged(query: value)),
                    onSearch: (value) => context.read<UsersBloc>().add(UsersSearchQueryChanged(query: value)),
                    onClear: () {
                      _searchController.clear();
                      _searchFocusNode.unfocus();
                      context.read<UsersBloc>().add(const UsersSearchQueryChanged(query: ''));
                    },
                  ),
                  PaginationDataTable(
                    columns: [
                      const PaginationDataColumn(label: 'Id'),
                      const PaginationDataColumn(label: 'Avatar'),
                      const PaginationDataColumn(label: 'Name'),
                      const PaginationDataColumn(label: 'Username'),
                      const PaginationDataColumn(label: 'Status'),
                      const PaginationDataColumn(label: 'Actions'),
                    ],
                    rows: List.generate(data.length, (index) {
                      return PaginationDataRow(
                        children: [
                          PaginationDataCell(child: Text(data[index].id.toString(), style: textTheme.titleSmall)),
                          PaginationDataCell(
                            child: OtherUserAvatarView(
                              avatarUrl: data[index].avatar?.file,
                              name: data[index].firstName,
                              size: 40,
                            ),
                          ),
                          PaginationDataCell(label: data[index].fullName),
                          PaginationDataCell(label: data[index].username),
                          PaginationDataCell(
                            child: Text(
                              data[index].isActive ? 'Active' : 'Not Active',
                              style: textTheme.labelLarge?.copyWith(
                                color: data[index].isActive ? statusColor.success : statusColor.pending,
                              ),
                            ),
                          ),
                          PaginationDataCell(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  style: IconButton.styleFrom(
                                    foregroundColor: colorScheme.onPrimaryContainer,
                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  onPressed: () {
                                    context.push('/user/user/view/${data[index].id}', extra: {'user': data[index]});
                                  },
                                  icon: const SvgIcon(SvgIcons.eye),
                                ),
                                IconButton(
                                  style: IconButton.styleFrom(
                                    foregroundColor: colorScheme.secondary,
                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  onPressed: () {
                                    context.push('/user/user/edit/${data[index].id}', extra: {'user': data[index]});
                                  },
                                  icon: const SvgIcon(SvgIcons.edit),
                                ),
                                IconButton(
                                  style: IconButton.styleFrom(
                                    foregroundColor: colorScheme.error,
                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  onPressed: () {},
                                  icon: const SvgIcon(SvgIcons.delete),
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
    final metadata = context.select<UsersBloc, PageMetadata>((bloc) => bloc.state.metadata);
    final currentPage = context.select<UsersBloc, int>((bloc) => bloc.state.currentPage);

    return PaginationDataTableFooter(
      totalPages: metadata.totalPages,
      currentPage: currentPage,
      onPageChanged: (page) => context.read<UsersBloc>().add(UsersPageChanged(page: page)),
      onPreviousPage: () => context.read<UsersBloc>().add(const UsersPreviousPage()),
      onNextPage: () => context.read<UsersBloc>().add(const UsersNextPage()),
    );
  }
}
