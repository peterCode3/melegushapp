import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/helpers/user_permission_helper.dart';
import 'package:melegush/src/presentation/presentation.dart';
import 'package:melegush/src/utils/utils.dart';

import 'logic/groups_bloc.dart';
import 'logic/groups_event.dart';

class UserGroupsScreen extends StatelessWidget {
  const UserGroupsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final hasMetadata = context.select<UserGroupsBloc, bool>((bloc) => bloc.state.metadata.totalPages > 0);

    return Scaffold(
      appBar: const AppToolbar(leading: MainDrawerButton()),
      body: const _UserGroupsContentView(),
      bottomNavigationBar: hasMetadata ? const _BottomBar() : null,
    );
  }
}

class _UserGroupsContentView extends StatefulWidget {
  const _UserGroupsContentView();

  @override
  State<_UserGroupsContentView> createState() => _UserGroupsContentViewState();
}

class _UserGroupsContentViewState extends State<_UserGroupsContentView> {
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
      context.read<UserGroupsBloc>().add(UserGroupsDeleted(id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final localizations = context.localizations;
    final data = context.select<UserGroupsBloc, List<GroupData>>((bloc) => bloc.state.data);
    final loading = context.select<UserGroupsBloc, bool>((bloc) => bloc.state.loading);

    final hasPermission = context.select<UserProfileBloc, UserPermissionChecker>((bloc) => bloc.permissionChecker);

    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: Spacing.medium),
          titleTextStyle: textTheme.titleLarge,
          title: Text(localizations.groupsScreenTitle),
          trailing:
              hasPermission(UserPermissionConstants.addGroups)
                  ? AddButton(
                    onPressed: () => context.push('/user/group/create'),
                    label: localizations.newGroupButtonLabel,
                  )
                  : null,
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
                        (value) => context.read<UserGroupsBloc>().add(UserGroupsSearchQueryChanged(query: value)),
                    onSearch: (value) => context.read<UserGroupsBloc>().add(UserGroupsSearchQueryChanged(query: value)),
                    onClear: () {
                      _searchController.clear();
                      _searchFocusNode.unfocus();
                      context.read<UserGroupsBloc>().add(const UserGroupsSearchQueryChanged(query: ''));
                    },
                  ),
                  PaginationDataTable(
                    columns: [
                      PaginationDataColumn(label: localizations.idColumnLabel),
                      PaginationDataColumn(label: localizations.titleColumnLabel),
                      PaginationDataColumn(label: localizations.nameColumnLabel),
                      PaginationDataColumn(label: localizations.actionsColumnLabel),
                    ],
                    rows: List.generate(data.length, (index) {
                      return PaginationDataRow(
                        children: [
                          PaginationDataCell(child: Text(data[index].id.toString(), style: textTheme.titleSmall)),
                          PaginationDataCell(label: data[index].title),
                          PaginationDataCell(label: data[index].name),
                          PaginationDataCell(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ViewIconButton(
                                  onPressed: () {
                                    context.push('/user/group/view/${data[index].id}', extra: {'group': data[index]});
                                  },
                                ),
                                if (hasPermission(UserPermissionConstants.editGroups))
                                  EditIconButton(
                                    onPressed: () {
                                      context.push('/user/group/edit/${data[index].id}', extra: {'group': data[index]});
                                    },
                                  ),
                                if (hasPermission(UserPermissionConstants.deleteGroups))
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
    final metadata = context.select<UserGroupsBloc, PageMetadata>((bloc) => bloc.state.metadata);
    final currentPage = context.select<UserGroupsBloc, int>((bloc) => bloc.state.currentPage);

    return PaginationDataTableFooter(
      totalPages: metadata.totalPages,
      currentPage: currentPage,
      onPageChanged: (page) => context.read<UserGroupsBloc>().add(UserGroupsPageChanged(page: page)),
      onPreviousPage: () => context.read<UserGroupsBloc>().add(const UserGroupsPreviousPage()),
      onNextPage: () => context.read<UserGroupsBloc>().add(const UserGroupsNextPage()),
    );
  }
}
