import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/extensions/build_context_extensions.dart';
import 'package:ui_components/ui_components.dart';

class CustomerSelectionSheet extends StatefulWidget {
  const CustomerSelectionSheet({super.key, required this.customers, required this.selectedCustomers});

  final List<CustomerData> customers;
  final List<CustomerData> selectedCustomers;

  @override
  State<CustomerSelectionSheet> createState() => _CustomerSelectionSheetState();
}

class _CustomerSelectionSheetState extends State<CustomerSelectionSheet> {
  late final ValueNotifier<List<CustomerData>> _customersNotifier;

  @override
  void initState() {
    super.initState();
    _customersNotifier = ValueNotifier(widget.selectedCustomers);
  }

  @override
  void dispose() {
    _customersNotifier.dispose();
    super.dispose();
  }

  void _onCustomerSelected(CustomerData group) {
    final customers = [..._customersNotifier.value];
    if (customers.any((element) => element.id == group.id)) {
      customers.removeWhere((element) => element.id == group.id);
    } else {
      customers.add(group);
    }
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
      header: BottomSheetHeader(title: Text(localizations.selectAssignedToTitle)),
      content: ListView.separated(
        padding: const EdgeInsets.all(Spacing.normal),
        itemCount: widget.customers.length,
        separatorBuilder: (context, index) => const Gap(Spacing.small),
        itemBuilder: (context, index) {
          final customer = widget.customers[index];

          return ValueListenableBuilder(
            valueListenable: _customersNotifier,
            builder: (context, selectedTypes, child) {
              if (selectedTypes.any((element) => element.id == customer.id)) {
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
      ),
      bottom: Material(
        color: colorScheme.surfaceContainer,
        child: BottomPersistenceBar(
          children: [
            ElevatedButton(
              style: ElevatedButtonPrimaryStyle(context),
              onPressed: _onApply,
              child: Text(localizations.applyButtonLabel),
            ),
          ],
        ),
      ),
    );
  }
}
