import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/resources/assets.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

import '../logic/customer_invoice_state.dart';
import 'customers_search_sheet.dart';

class CustomerInvoiceFilterSheet extends StatefulWidget {
  const CustomerInvoiceFilterSheet({super.key, required this.filter, required this.hasFilter, this.filterData});

  final FinanceCustomerInvoiceFilter? filter;
  final FinanceInvoiceFilterData? filterData;
  final bool hasFilter;

  @override
  State<CustomerInvoiceFilterSheet> createState() => _CustomerInvoiceFilterSheetState();
}

class _CustomerInvoiceFilterSheetState extends State<CustomerInvoiceFilterSheet> {
  late final ValueNotifier<Set<InvoiceStatus>> _statusNotifier;
  late final ValueNotifier<DateTime?> _startDateNotifier;
  late final ValueNotifier<DateTime?> _endDateNotifier;
  late final ValueNotifier<Set<CustomerData>> _customersNotifier;

  @override
  void initState() {
    super.initState();
    _statusNotifier = ValueNotifier(widget.filter?.status.toSet() ?? const <InvoiceStatus>{});
    _startDateNotifier = ValueNotifier(widget.filter?.startDate);
    _endDateNotifier = ValueNotifier(widget.filter?.endDate);
    _customersNotifier = ValueNotifier(widget.filter?.customers.toSet() ?? const <CustomerData>{});
  }

  @override
  void dispose() {
    _statusNotifier.dispose();
    _startDateNotifier.dispose();
    _endDateNotifier.dispose();
    _customersNotifier.dispose();
    super.dispose();
  }

  void _onCancel() {
    context.navigator.pop();
  }

  void _onClearFilters() {
    context.navigator.pop(const FinanceCustomerInvoiceFilter());
  }

  void _onApply() {
    context.navigator.pop(
      FinanceCustomerInvoiceFilter(
        status: _statusNotifier.value.toList(),
        startDate: _startDateNotifier.value,
        endDate: _endDateNotifier.value,
        customers: _customersNotifier.value,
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

  Future<void> _showCustomersSearchSheet() async {
    final result = await showCommonBottomSheet<List<CustomerData>>(
      context: context,
      builder: (context) {
        return CustomersSearchSheet(
          customers: widget.filterData?.customer ?? [],
          selectedCustomers: _customersNotifier.value.toList(),
        );
      },
    );
    if (result != null) {
      _customersNotifier.value = result.toSet();
    }
  }

  void _onCustomerRemoved(CustomerData customer) {
    final customers = {..._customersNotifier.value};
    customers.removeWhere((element) => element.id == customer.id);
    _customersNotifier.value = customers;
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
                builder: (context, types, _) {
                  return Wrap(
                    spacing: Spacing.small,
                    runSpacing: Spacing.small,
                    children: [
                      SelectionChip(
                        selected: types.contains(InvoiceStatus.unpaid),
                        label: localizations.unpaidStatusLabel,
                        onPressed: () => _onStatusSelected(InvoiceStatus.unpaid),
                      ),
                      SelectionChip(
                        selected: types.contains(InvoiceStatus.partiallyPaid),
                        label: localizations.partiallyPaidStatusLabel,
                        onPressed: () => _onStatusSelected(InvoiceStatus.partiallyPaid),
                      ),
                      SelectionChip(
                        selected: types.contains(InvoiceStatus.paid),
                        label: localizations.paidStatusLabel,
                        onPressed: () => _onStatusSelected(InvoiceStatus.paid),
                      ),
                    ],
                  );
                },
              ),
            ),
            const Divider(),
            ListTile(visualDensity: VisualDensity.compact, title: Text(localizations.startDateFilterTitle)),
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
                        hintText: localizations.startDateFieldHint,
                        suffixIcon: IconButton(onPressed: _chooseStartDate, icon: const SvgIcon(SvgIcons.calendar)),
                      ),
                      child: startDate == null ? null : Text(startDate.toLocalString(AppConstants.localDateFormat)),
                    ),
                  );
                },
              ),
            ),
            const Divider(),
            ListTile(visualDensity: VisualDensity.compact, title: Text(localizations.endDateFilterTitle)),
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
                        hintText: localizations.endDateFieldHint,
                        suffixIcon: IconButton(onPressed: _chooseEndDate, icon: const SvgIcon(SvgIcons.calendar)),
                      ),
                      child: endDate == null ? null : Text(endDate.toLocalString(AppConstants.localDateFormat)),
                    ),
                  );
                },
              ),
            ),
            const Divider(),
            if (widget.filterData?.customer.isNotEmpty ?? false) ...[
              ListTile(visualDensity: VisualDensity.compact, title: Text(localizations.customersFilterTitle)),
              Padding(
                padding: const EdgeInsets.fromLTRB(Spacing.normal, Spacing.none, Spacing.normal, Spacing.normal),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      onTap: _showCustomersSearchSheet,
                      readOnly: true,
                      decoration: InputDecoration(
                        filled: true,
                        hintText: localizations.searchCustomersFieldHint,
                        prefixIcon: const Padding(padding: EdgeInsets.all(Spacing.medium), child: SvgIcon(
                            SvgIcons.search)),
                      ),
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
                              final customer = selectedCustomers.elementAt(index);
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
              ),
              const Divider(),
            ],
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
