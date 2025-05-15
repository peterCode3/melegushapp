import 'dart:async';

import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/extensions/build_context_extensions.dart';
import 'package:ui_components/ui_components.dart';

import '../logic/users_state.dart';
import 'groups_search_sheet.dart';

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

  void _onTypeSelected(UserType type) {
    final types = {..._typesNotifier.value};
    if (types.contains(type)) {
      types.remove(type);
    } else {
      types.add(type);
    }
    _typesNotifier.value = types;
  }

  Future<void> _showGroupsSearchSheet() async {
    final result = await showCommonBottomSheet<List<GroupData>>(
      context: context,
      builder: (context) {
        return GroupsSearchSheet(groups: widget.filterData.groups, selectedGroups: _groupsNotifier.value.toList());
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
    final localizations = context.localizations;

    return BottomSheetLayout(
      header: const BottomSheetHeader(title: Text('Filters')),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(visualDensity: VisualDensity.compact, title: Text(localizations.statusFilterTitle)),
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
                        label: localizations.allLabel,
                        onPressed: () => _onStatusSelected(UserStatus.all),
                      ),
                      SelectionChip(
                        selected: status == UserStatus.active,
                        label: localizations.activeStatusLabel,
                        onPressed: () => _onStatusSelected(UserStatus.active),
                      ),
                      SelectionChip(
                        selected: status == UserStatus.notActive,
                        label: localizations.notActiveStatusLabel,
                        onPressed: () => _onStatusSelected(UserStatus.notActive),
                      ),
                    ],
                  );
                },
              ),
            ),
            const Divider(),
            ListTile(visualDensity: VisualDensity.compact, title: Text(localizations.userTypeFilterTitle)),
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
                        label: localizations.staffUserTypeLabel,
                        onPressed: () => _onTypeSelected(UserType.staff),
                      ),
                      SelectionChip(
                        selected: types.contains(UserType.superuser),
                        label: localizations.superuserTypeLabel,
                        onPressed: () => _onTypeSelected(UserType.superuser),
                      ),
                    ],
                  );
                },
              ),
            ),
            const Divider(),
            ListTile(visualDensity: VisualDensity.compact, title: Text(localizations.groupsFilterLabel)),
            Padding(
              padding: const EdgeInsets.fromLTRB(Spacing.normal, Spacing.none, Spacing.normal, Spacing.normal),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    onTap: _showGroupsSearchSheet,
                    readOnly: true,
                    decoration: InputDecoration(
                      filled: true,
                      hintText: localizations.searchGroupsFieldHint,
                      prefixIcon: const Padding(
                        padding: EdgeInsets.all(Spacing.medium),
                        child: SvgIcon(SvgIcons.search),
                      ),
                    ),
                  ),
                  ValueListenableBuilder(
                    valueListenable: _groupsNotifier,
                    builder: (context, selectedGroups, child) {
                      if (selectedGroups.isEmpty) return const SizedBox.shrink();

                      return SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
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
