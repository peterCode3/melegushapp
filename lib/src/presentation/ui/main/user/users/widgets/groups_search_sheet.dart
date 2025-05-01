import 'dart:async';

import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/extensions/build_context_extensions.dart';
import 'package:stream_transform/stream_transform.dart';
import 'package:ui_components/ui_components.dart';

class GroupsSearchSheet extends StatefulWidget {
  const GroupsSearchSheet({super.key, required this.groups, required this.selectedGroups});

  final List<GroupData> groups;
  final List<GroupData> selectedGroups;

  @override
  State<GroupsSearchSheet> createState() => _GroupsSearchSheetState();
}

class _GroupsSearchSheetState extends State<GroupsSearchSheet> {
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

    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      if (mounted) _searchResultController.add(widget.groups);
    });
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
      _searchResultController.add(widget.groups);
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
                  hintText: context.localizations.searchGroupFieldHint,
                  onChanged: _onSearchQueryChanged,
                  onSearch: _onSearchQueryChanged,
                  onClear: () {},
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
