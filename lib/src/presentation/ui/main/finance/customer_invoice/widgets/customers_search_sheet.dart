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

class CustomersSearchSheet extends StatefulWidget {
  const CustomersSearchSheet({super.key, required this.customers, required this.selectedCustomers});

  final List<CustomerData> customers;
  final List<CustomerData> selectedCustomers;

  @override
  State<CustomersSearchSheet> createState() => _CustomersSearchSheetState();
}

class _CustomersSearchSheetState extends State<CustomersSearchSheet> {
  late final StreamController<String> _searchQueryController;
  late final StreamSubscription<String> _searchQuerySubscription;
  late final StreamController<List<CustomerData>> _searchResultController;
  late final ValueNotifier<List<CustomerData>> _customersNotifier;
  late final TextEditingController _controller;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _customersNotifier = ValueNotifier(widget.selectedCustomers);
    _controller = TextEditingController();
    _focusNode = FocusNode();

    _searchQueryController = StreamController<String>.broadcast();
    _searchResultController = StreamController<List<CustomerData>>.broadcast();
    _searchQuerySubscription = _searchQueryController.stream
        .throttle(const Duration(milliseconds: 500), trailing: true)
        .listen(_performSearch);

    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      if (mounted) _searchResultController.add(widget.customers);
    });
  }

  @override
  void dispose() {
    _customersNotifier.dispose();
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
      _searchResultController.add(widget.customers);
      return;
    }

    final queryRegex = RegExp(searchQuery, caseSensitive: false);
    final results = widget.customers.where((customer) => customer.fullName.contains(queryRegex)).toList();
    _searchResultController.add(results);
  }

  void _onCustomerSelected(CustomerData customer) {
    final customers = [..._customersNotifier.value];
    if (customers.any((element) => element.id == customer.id)) {
      customers.removeWhere((element) => element.id == customer.id);
    } else {
      customers.add(customer);
    }
    _customersNotifier.value = customers;
  }

  void _onCustomerRemoved(CustomerData customer) {
    final customers = [..._customersNotifier.value];
    customers.removeWhere((element) => element.id == customer.id);
    _customersNotifier.value = customers;
  }

  void _onApply() {
    context.navigator.pop(_customersNotifier.value);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData(:textTheme, :colorScheme) = context.theme;
    final localizations = context.localizations;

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
                  hintText: localizations.searchCustomerFieldHint,
                  onChanged: _onSearchQueryChanged,
                  onSearch: _onSearchQueryChanged,
                  onClear: () {},
                ),
                ValueListenableBuilder(
                  valueListenable: _customersNotifier,
                  builder: (context, selectedCustomers, child) {
                    if (selectedCustomers.isEmpty) return const SizedBox.shrink();

                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        spacing: Spacing.small,
                        children: List.generate(selectedCustomers.length, (index) {
                          final customer = selectedCustomers[index];
                          return Chip(
                            label: Text(customer.fullName),
                            deleteIcon: const SvgIcon(SvgIcons.close),
                            onDeleted: () => _onCustomerRemoved(customer),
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
                  final customers = snapshot.data ?? [];
                  if (customers.isNotEmpty) {
                    return ListView.separated(
                      itemCount: customers.length,
                      separatorBuilder: (context, index) => const Gap(Spacing.small),
                      itemBuilder: (context, index) {
                        final customer = customers[index];
                        return ValueListenableBuilder(
                          valueListenable: _customersNotifier,
                          builder: (context, selectedCustomers, child) {
                            if (selectedCustomers.any((element) => element.id == customer.id)) {
                              return Card(
                                shape: Shapes.medium.copyWith(side: BorderSide(color: colorScheme.primary, width: 2)),
                                clipBehavior: Clip.antiAlias,
                                child: child,
                              );
                            }
                            return Card(clipBehavior: Clip.antiAlias, child: child!);
                          },
                          child: ListTile(onTap: () => _onCustomerSelected(customer), title: Text(customer.fullName)),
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
