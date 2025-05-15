import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/utils/utils.dart';

import '../logic/customer_invoice_state.dart';

class LogisticCustomerInvoiceFilterSheet extends StatefulWidget {
  const LogisticCustomerInvoiceFilterSheet({super.key, required this.filter, required this.hasFilter, this.filterData});

  final LogisticCustomerInvoiceFilter? filter;
  final LogisticCustomerInvoiceFilterData? filterData;
  final bool hasFilter;

  @override
  State<LogisticCustomerInvoiceFilterSheet> createState() => _LogisticCustomerInvoiceFilterSheetState();
}

class _LogisticCustomerInvoiceFilterSheetState extends State<LogisticCustomerInvoiceFilterSheet> {
  late final ValueNotifier<Set<int>> _invoiceTypesNotifier;

  @override
  void initState() {
    super.initState();
    _invoiceTypesNotifier = ValueNotifier(widget.filter?.types ?? const {});
  }

  @override
  void dispose() {
    _invoiceTypesNotifier.dispose();
    super.dispose();
  }

  void _onCancel() {
    context.navigator.pop();
  }

  void _onClearFilters() {
    context.navigator.pop(const LogisticCustomerInvoiceFilter());
  }

  void _onApply() {
    context.navigator.pop(LogisticCustomerInvoiceFilter(types: _invoiceTypesNotifier.value));
  }

  void _onStatusSelected(CustomerInvoiceType type) {
    final types = {..._invoiceTypesNotifier.value};
    if (types.contains(type.id)) {
      types.remove(type.id);
    } else {
      types.add(type.id);
    }
    _invoiceTypesNotifier.value = types;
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
            ListTile(visualDensity: VisualDensity.compact, title: Text(localizations.typeFilterTitle)),
            Padding(
              padding: const EdgeInsets.fromLTRB(Spacing.normal, Spacing.none, Spacing.normal, Spacing.normal),
              child: ValueListenableBuilder(
                valueListenable: _invoiceTypesNotifier,
                builder: (context, selectedTypes, _) {
                  final types = widget.filterData?.type ?? [];
                  return Wrap(
                    spacing: Spacing.small,
                    runSpacing: Spacing.small,
                    children: List.generate(types.length, (index) {
                      final type = types[index];
                      return SelectionChip(
                        selected: selectedTypes.contains(type.id),
                        label: type.name,
                        onPressed: () => _onStatusSelected(type),
                      );
                    }),
                  );
                },
              ),
            ),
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
