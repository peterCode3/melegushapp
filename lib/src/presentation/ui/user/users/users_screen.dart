import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/helpers/user_permission_helper.dart';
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

    final filter = usersState.filter;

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
              bool showFilters = context.select<UsersBloc, bool>((bloc) => bloc.state.filterData.data != null);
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

  Future<void> _delete(BuildContext context, int id) async {
    final result = await showCommonBottomSheet<bool>(
      context: context,
      isScrollControlled: false,
      builder: (context) => const DeleteSheet(),
    );
    if ((result ?? false) && context.mounted) {
      context.read<UsersBloc>().add(UsersDeleted(id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme, :extension) = context.theme;
    final statusColor = extension<StatusColor>()!;
    final localizations = context.localizations;
    final data = context.select<UsersBloc, List<UserData>>((bloc) => bloc.state.data);
    final loading = context.select<UsersBloc, bool>((bloc) => bloc.state.loading);

    final hasPermission = context.select<UserProfileBloc, UserPermissionChecker>((bloc) => bloc.permissionChecker);

    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: Spacing.medium),
          titleTextStyle: textTheme.titleLarge,
          title: Text(localizations.usersScreenTitle),
          trailing:
              hasPermission(UserPermissionConstants.addUsers)
                  ? AddButton(
                    onPressed: () => context.push('/user/user/create'),
                    label: localizations.newUserButtonLabel,
                  )
                  : null,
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
                    hintText: localizations.searchFieldHint,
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
                      PaginationDataColumn(label: localizations.idColumnLabel),
                      PaginationDataColumn(label: localizations.avatarColumnLabel),
                      PaginationDataColumn(label: localizations.nameColumnLabel),
                      PaginationDataColumn(label: localizations.usernameColumnLabel),
                      PaginationDataColumn(label: localizations.statusColumnLabel),
                      PaginationDataColumn(label: localizations.actionsColumnLabel),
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
                              data[index].isActive
                                  ? localizations.activeStatusLabel
                                  : localizations.notActiveStatusLabel,
                              style: textTheme.labelLarge?.copyWith(
                                color: data[index].isActive ? statusColor.success : statusColor.pending,
                              ),
                            ),
                          ),
                          PaginationDataCell(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ViewIconButton(
                                  onPressed: () {
                                    context.push('/user/user/view/${data[index].id}', extra: {'user': data[index]});
                                  },
                                ),
                                if (hasPermission(UserPermissionConstants.editUsers))
                                  EditIconButton(
                                    onPressed: () {
                                      context.push('/user/user/edit/${data[index].id}', extra: {'user': data[index]});
                                    },
                                  ),
                                if (hasPermission(UserPermissionConstants.deleteUsers))
                                  DeleteIconButton(onPressed: () => _delete(context, data[index].id)),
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
