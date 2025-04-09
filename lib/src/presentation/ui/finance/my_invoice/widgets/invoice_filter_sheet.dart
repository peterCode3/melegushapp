import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/resources/assets.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

import '../logic/my_invoice_state.dart';

class InvoiceFilterSheet extends StatefulWidget {
  const InvoiceFilterSheet({super.key, required this.filter, required this.hasFilter});

  final FinanceInvoiceFilter? filter;
  final bool hasFilter;

  @override
  State<InvoiceFilterSheet> createState() => _InvoiceFilterSheetState();
}

class _InvoiceFilterSheetState extends State<InvoiceFilterSheet> {
  late final ValueNotifier<Set<InvoiceStatus>> _statusNotifier;
  late final ValueNotifier<DateTime?> _startDateNotifier;
  late final ValueNotifier<DateTime?> _endDateNotifier;

  @override
  void initState() {
    super.initState();
    _statusNotifier = ValueNotifier(widget.filter?.status.toSet() ?? const <InvoiceStatus>{});
    _startDateNotifier = ValueNotifier(widget.filter?.startDate);
    _endDateNotifier = ValueNotifier(widget.filter?.endDate);
  }

  @override
  void dispose() {
    _statusNotifier.dispose();
    _startDateNotifier.dispose();
    _endDateNotifier.dispose();
    super.dispose();
  }

  void _onCancel() {
    context.navigator.pop();
  }

  void _onClearFilters() {
    context.navigator.pop(const FinanceInvoiceFilter());
  }

  void _onApply() {
    context.navigator.pop(
      FinanceInvoiceFilter(
        status: _statusNotifier.value.toList(),
        startDate: _startDateNotifier.value,
        endDate: _endDateNotifier.value,
      ),
    );
  }

  void _onStatusSelected(InvoiceStatus status) {
    final types = {..._statusNotifier.value};
    if (types.contains(status)) {
      types.remove(status);
    } else {
      types.add(status);
    }
    _statusNotifier.value = types;
  }

  Future<void> _chooseStartDate() async {
    final now = DateTime.now();
    final firstDate = now.subtract(const Duration(days: 5 * 365));
    final lastDate = _endDateNotifier.value ?? now;
    final selectedDate = _startDateNotifier.value;
    final dateResult = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (dateResult == null || !mounted) return;
    _startDateNotifier.value = dateResult;
  }

  Future<void> _chooseEndDate() async {
    final now = DateTime.now();
    final firstDate = _startDateNotifier.value ?? now.subtract(const Duration(days: 365));
    final lastDate = now;
    final selectedDate = _endDateNotifier.value;
    final dateResult = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (dateResult == null || !mounted) return;
    _endDateNotifier.value = dateResult;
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
                builder: (context, types, _) {
                  return Wrap(
                    spacing: Spacing.small,
                    runSpacing: Spacing.small,
                    children: [
                      SelectionChip(
                        selected: types.contains(InvoiceStatus.unpaid),
                        label: 'Unpaid',
                        onPressed: () => _onStatusSelected(InvoiceStatus.unpaid),
                      ),
                      SelectionChip(
                        selected: types.contains(InvoiceStatus.partiallyPaid),
                        label: 'Partially Paid',
                        onPressed: () => _onStatusSelected(InvoiceStatus.partiallyPaid),
                      ),
                      SelectionChip(
                        selected: types.contains(InvoiceStatus.paid),
                        label: 'Paid',
                        onPressed: () => _onStatusSelected(InvoiceStatus.paid),
                      ),
                    ],
                  );
                },
              ),
            ),
            const Divider(),
            const ListTile(visualDensity: VisualDensity.compact, title: Text('Start Date')),
            Padding(
              padding: const EdgeInsets.fromLTRB(Spacing.normal, Spacing.none, Spacing.normal, Spacing.normal),
              child: ValueListenableBuilder(
                valueListenable: _startDateNotifier,
                builder: (context, startDate, child) {
                  return GestureDetector(
                    onTap: _chooseStartDate,
                    child: InputDecorator(
                      isEmpty: startDate == null,
                      decoration: InputDecoration(
                        hintText: 'Start Date',
                        suffixIcon: IconButton(onPressed: _chooseStartDate, icon: const SvgIcon(SvgIcons.calendar)),
                      ),
                      child: startDate == null ? null : Text(startDate.toLocalString(AppConstants.localDateFormat)),
                    ),
                  );
                },
              ),
            ),
            const Divider(),
            const ListTile(visualDensity: VisualDensity.compact, title: Text('End Date')),
            Padding(
              padding: const EdgeInsets.fromLTRB(Spacing.normal, Spacing.none, Spacing.normal, Spacing.normal),
              child: ValueListenableBuilder(
                valueListenable: _endDateNotifier,
                builder: (context, endDate, child) {
                  return GestureDetector(
                    onTap: _chooseEndDate,
                    child: InputDecorator(
                      isEmpty: endDate == null,
                      decoration: InputDecoration(
                        hintText: 'End Date',
                        suffixIcon: IconButton(onPressed: _chooseEndDate, icon: const SvgIcon(SvgIcons.calendar)),
                      ),
                      child: endDate == null ? null : Text(endDate.toLocalString(AppConstants.localDateFormat)),
                    ),
                  );
                },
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
