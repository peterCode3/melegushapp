import 'dart:async';

import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/components/filter/filter_action_bar.dart';
import 'package:melegush/src/presentation/components/filter/selection_chip.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/extensions/build_context_extensions.dart';
import 'package:stream_transform/stream_transform.dart';
import 'package:ui_components/ui_components.dart';

import '../logic/users_state.dart';

class UsersFilterSheet extends StatefulWidget {
  const UsersFilterSheet({super.key, required this.filter, required this.hasFilter, required this.filterData});

  final UsersFilterData filterData;
  final UsersFilter? filter;
  final bool hasFilter;

  @override
  State<UsersFilterSheet> createState() => _UsersFilterSheetState();
}

class _UsersFilterSheetState extends State<UsersFilterSheet> {
  late final ValueNotifier<UserStatus> _statusNotifier;
  late final ValueNotifier<Set<UserType>> _typesNotifier;
  late final ValueNotifier<Set<GroupData>> _groupsNotifier;

  @override
  void initState() {
    super.initState();
    _statusNotifier = ValueNotifier(widget.filter?.status ?? UserStatus.all);
    _typesNotifier = ValueNotifier(widget.filter?.types ?? const <UserType>{});
    _groupsNotifier = ValueNotifier(widget.filter?.groups ?? const <GroupData>{});
  }

  @override
  void dispose() {
    _statusNotifier.dispose();
    _typesNotifier.dispose();
    _groupsNotifier.dispose();
    super.dispose();
  }

  void _onCancel() {
    context.navigator.pop();
  }

  void _onClearFilters() {
    context.navigator.pop(const UsersFilter());
  }

  void _onApply() {
    context.navigator.pop(
      UsersFilter(status: _statusNotifier.value, types: _typesNotifier.value, groups: _groupsNotifier.value),
    );
  }

  void _onStatusSelected(UserStatus status) {
    _statusNotifier.value = status;
  }

  void _onTypeSelected(UserType superuser) {
    final types = {..._typesNotifier.value};
    if (types.contains(superuser)) {
      types.remove(superuser);
    } else {
      types.add(superuser);
    }
    _typesNotifier.value = types;
  }

  Future<void> _showGroupsSearchSheet() async {
    final result = await showCommonBottomSheet<List<GroupData>>(
      context: context,
      builder: (context) {
        return _GroupsSearchSheet(groups: widget.filterData.groups, selectedGroups: _groupsNotifier.value.toList());
      },
    );
    if (result != null) {
      _groupsNotifier.value = result.toSet();
    }
  }

  void _onGroupRemoved(GroupData group) {
    final groups = {..._groupsNotifier.value};
    groups.removeWhere((element) => element.id == group.id);
    _groupsNotifier.value = groups;
  }

  @override
  Widget build(BuildContext context) {
    return BottomSheetLayout(
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(visualDensity: VisualDensity.compact, title: Text('Status')),
            Padding(
              padding: const EdgeInsets.fromLTRB(Spacing.normal, Spacing.none, Spacing.normal, Spacing.normal),
              child: ValueListenableBuilder(
                valueListenable: _statusNotifier,
                builder: (context, status, _) {
                  return Wrap(
                    spacing: Spacing.small,
                    runSpacing: Spacing.small,
                    children: [
                      SelectionChip(
                        selected: status == UserStatus.all,
                        label: 'All',
                        onPressed: () => _onStatusSelected(UserStatus.all),
                      ),
                      SelectionChip(
                        selected: status == UserStatus.active,
                        label: 'Active',
                        onPressed: () => _onStatusSelected(UserStatus.active),
                      ),
                      SelectionChip(
                        selected: status == UserStatus.notActive,
                        label: 'Not Active',
                        onPressed: () => _onStatusSelected(UserStatus.notActive),
                      ),
                    ],
                  );
                },
              ),
            ),
            const Divider(),
            const ListTile(visualDensity: VisualDensity.compact, title: Text('User Type')),
            Padding(
              padding: const EdgeInsets.fromLTRB(Spacing.normal, Spacing.none, Spacing.normal, Spacing.normal),
              child: ValueListenableBuilder(
                valueListenable: _typesNotifier,
                builder: (context, types, _) {
                  return Wrap(
                    spacing: Spacing.small,
                    runSpacing: Spacing.small,
                    children: [
                      SelectionChip(
                        selected: types.contains(UserType.staff),
                        label: 'Staff',
                        onPressed: () => _onTypeSelected(UserType.staff),
                      ),
                      SelectionChip(
                        selected: types.contains(UserType.superuser),
                        label: 'Superuser',
                        onPressed: () => _onTypeSelected(UserType.superuser),
                      ),
                    ],
                  );
                },
              ),
            ),
            const Divider(),
            const ListTile(visualDensity: VisualDensity.compact, title: Text('Groups')),
            Padding(
              padding: const EdgeInsets.fromLTRB(Spacing.normal, Spacing.none, Spacing.normal, Spacing.normal),
              child: Column(
                children: [
                  TextFormField(
                    onTap: _showGroupsSearchSheet,
                    readOnly: true,
                    decoration: const InputDecoration(
                      filled: true,
                      hintText: 'Search Groups',
                      prefixIcon: Padding(padding: EdgeInsets.all(Spacing.medium), child: SvgIcon(SvgIcons.search)),
                    ),
                  ),
                  ValueListenableBuilder(
                    valueListenable: _groupsNotifier,
                    builder: (context, selectedGroups, child) {
                      if (selectedGroups.isEmpty) return const SizedBox.shrink();

                      return SingleChildScrollView(
                        child: Row(
                          spacing: Spacing.small,
                          children: List.generate(selectedGroups.length, (index) {
                            final group = selectedGroups.elementAt(index);
                            return Chip(
                              label: Text(group.title),
                              deleteIcon: const SvgIcon(SvgIcons.close),
                              onDeleted: () => _onGroupRemoved(group),
                            );
                          }),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const Divider(),
          ],
        ),
      ),
      bottom: FilterActionsBar(
        hasFilterApplied: widget.hasFilter,
        onCancel: _onCancel,
        onClearFilters: _onClearFilters,
        onApply: _onApply,
      ),
    );
  }
}

class _GroupsSearchSheet extends StatefulWidget {
  const _GroupsSearchSheet({required this.groups, required this.selectedGroups});

  final List<GroupData> groups;
  final List<GroupData> selectedGroups;

  @override
  State<_GroupsSearchSheet> createState() => _GroupsSearchSheetState();
}

class _GroupsSearchSheetState extends State<_GroupsSearchSheet> {
  late final StreamController<String> _searchQueryController;
  late final StreamSubscription<String> _searchQuerySubscription;
  late final StreamController<List<GroupData>> _searchResultController;
  late final ValueNotifier<List<GroupData>> _groupsNotifier;
  late final TextEditingController _controller;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _groupsNotifier = ValueNotifier(widget.selectedGroups);
    _controller = TextEditingController();
    _focusNode = FocusNode();

    _searchQueryController = StreamController<String>.broadcast();
    _searchResultController = StreamController<List<GroupData>>.broadcast();
    _searchQuerySubscription = _searchQueryController.stream
        .throttle(const Duration(milliseconds: 500), trailing: true)
        .listen(_performSearch);
  }

  @override
  void dispose() {
    _groupsNotifier.dispose();
    _controller.dispose();
    _focusNode.dispose();

    _searchQueryController.close();
    _searchQuerySubscription.cancel();
    _searchResultController.close();
    super.dispose();
  }

  void _onSearchQueryChanged(String value) {
    _searchQueryController.add(value.trim());
  }

  void _performSearch(String event) {
    String searchQuery = event.trim().toLowerCase();
    if (searchQuery.isEmpty) {
      _searchResultController.add([]);
      return;
    }

    final queryRegex = RegExp(searchQuery, caseSensitive: false);
    final results =
        widget.groups.where((group) => group.name.contains(queryRegex) || group.title.contains(queryRegex)).toList();
    _searchResultController.add(results);
  }

  void _onGroupSelected(GroupData group) {
    final groups = [..._groupsNotifier.value];
    if (groups.any((element) => element.id == group.id)) {
      groups.removeWhere((element) => element.id == group.id);
    } else {
      groups.add(group);
    }
    _groupsNotifier.value = groups;
  }

  void _onGroupRemoved(GroupData group) {
    final groups = [..._groupsNotifier.value];
    groups.removeWhere((element) => element.id == group.id);
    _groupsNotifier.value = groups;
  }

  void _onApply() {
    context.navigator.pop(_groupsNotifier.value);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData(:textTheme, :colorScheme) = context.theme;

    return BottomSheetLayout(
      content: SafeArea(
        bottom: false,
        minimum: const EdgeInsets.all(Spacing.normal),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Spacing.small,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SearchInputField(
                  controller: _controller,
                  focusNode: _focusNode,
                  hintText: 'Search Group',
                  onChanged: _onSearchQueryChanged,
                  onSearch: _onSearchQueryChanged,
                  onClear: () {},
                ),
                ValueListenableBuilder(
                  valueListenable: _groupsNotifier,
                  builder: (context, selectedGroups, child) {
                    if (selectedGroups.isEmpty) return const SizedBox.shrink();

                    return SingleChildScrollView(
                      child: Row(
                        spacing: Spacing.small,
                        children: List.generate(selectedGroups.length, (index) {
                          final group = selectedGroups[index];
                          return Chip(
                            label: Text(group.title),
                            deleteIcon: const SvgIcon(SvgIcons.close),
                            onDeleted: () => _onGroupRemoved(group),
                          );
                        }),
                      ),
                    );
                  },
                ),
              ],
            ),
            Expanded(
              child: StreamBuilder(
                stream: _searchResultController.stream,
                builder: (context, snapshot) {
                  final groups = snapshot.data ?? [];
                  if (groups.isNotEmpty) {
                    return ListView.separated(
                      itemCount: groups.length,
                      separatorBuilder: (context, index) => const Gap(Spacing.small),
                      itemBuilder: (context, index) {
                        final group = groups[index];
                        return ValueListenableBuilder(
                          valueListenable: _groupsNotifier,
                          builder: (context, selectedGroups, child) {
                            if (selectedGroups.any((element) => element.id == group.id)) {
                              return Card(
                                shape: Shapes.medium.copyWith(side: BorderSide(color: colorScheme.primary, width: 2)),
                                clipBehavior: Clip.antiAlias,
                                child: child,
                              );
                            }
                            return Card(clipBehavior: Clip.antiAlias, child: child!);
                          },
                          child: ListTile(onTap: () => _onGroupSelected(group), title: Text(group.title)),
                        );
                      },
                    );
                  }

                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
      bottom: Material(
        color: colorScheme.surfaceContainer,
        child: BottomPersistenceBar(
          children: [
            ElevatedButton(style: ElevatedButtonPrimaryStyle(context), onPressed: _onApply, child: const Text('Apply')),
          ],
        ),
      ),
    );
  }
}
