import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/resources/assets.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

import '../logic/vehicles_state.dart';

class LogisticVehiclesFilterSheet extends StatefulWidget {
  const LogisticVehiclesFilterSheet({super.key, required this.filter, required this.hasFilter, this.filterData});

  final LogisticVehiclesFilter? filter;
  final LogisticVehicleFilterData? filterData;
  final bool hasFilter;

  @override
  State<LogisticVehiclesFilterSheet> createState() => _LogisticVehiclesFilterSheetState();
}

class _LogisticVehiclesFilterSheetState extends State<LogisticVehiclesFilterSheet> {
  late final ValueNotifier<int?> _destinationNotifier;
  late final ValueNotifier<int?> _customerNotifier;
  late final ValueNotifier<int?> _statusNotifier;

  @override
  void initState() {
    super.initState();
    _destinationNotifier = ValueNotifier(widget.filter?.destination);
    _customerNotifier = ValueNotifier(widget.filter?.customer);
    _statusNotifier = ValueNotifier(widget.filter?.status);
  }

  @override
  void dispose() {
    _destinationNotifier.dispose();
    _customerNotifier.dispose();
    _statusNotifier.dispose();
    super.dispose();
  }

  void _onCancel() {
    context.navigator.pop();
  }

  void _onClearFilters() {
    context.navigator.pop(const LogisticVehiclesFilter());
  }

  void _onApply() {
    context.navigator.pop(
      LogisticVehiclesFilter(
        status: _statusNotifier.value,
        customer: _customerNotifier.value,
        destination: _destinationNotifier.value,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final languageCode = context.locale.languageCode;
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
                  final statuses = widget.filterData?.status ?? [];

                  return DropdownButtonFormField<int>(
                    value: statuses.isEmpty ? null : status,
                    items: List.generate(statuses.length, (index) {
                      final status = statuses[index];
                      return DropdownMenuItem(
                        value: status.id,
                        child: Text(status.name.byLocale(languageCode), softWrap: false, overflow: TextOverflow.fade),
                      );
                    }),
                    onChanged: (value) => _statusNotifier.value = value,
                    isExpanded: true,
                    decoration: InputDecoration(
                      hintText: localizations.selectStatusHint,
                      suffixIcon:
                          status == null
                              ? null
                              : IconButton(
                                onPressed: () => _statusNotifier.value = null,
                                icon: const SvgIcon(SvgIcons.close),
                              ),
                    ),
                  );
                },
              ),
            ),
            const Divider(),
            ListTile(visualDensity: VisualDensity.compact, title: Text(localizations.customerFilterTitle)),
            Padding(
              padding: const EdgeInsets.fromLTRB(Spacing.normal, Spacing.none, Spacing.normal, Spacing.normal),
              child: ValueListenableBuilder(
                valueListenable: _customerNotifier,
                builder: (context, customer, _) {
                  final customers = widget.filterData?.customer ?? [];

                  return DropdownButtonFormField<int>(
                    value: customers.isEmpty ? null : customer,
                    items: List.generate(customers.length, (index) {
                      final customer = customers[index];
                      return DropdownMenuItem(
                        value: customer.id,
                        child: Text(customer.fullName, softWrap: false, overflow: TextOverflow.fade),
                      );
                    }),
                    onChanged: (value) => _customerNotifier.value = value,
                    isExpanded: true,
                    decoration: InputDecoration(
                      hintText: localizations.selectCustomerFieldHint,
                      suffixIcon:
                          customer == null
                              ? null
                              : IconButton(
                                onPressed: () => _customerNotifier.value = null,
                                icon: const SvgIcon(SvgIcons.close),
                              ),
                    ),
                  );
                },
              ),
            ),
            const Divider(),
            ListTile(visualDensity: VisualDensity.compact, title: Text(localizations.destinationFilterTitle)),
            Padding(
              padding: const EdgeInsets.fromLTRB(Spacing.normal, Spacing.none, Spacing.normal, Spacing.normal),
              child: ValueListenableBuilder(
                valueListenable: _destinationNotifier,
                builder: (context, destination, _) {
                  final destinations = widget.filterData?.destination ?? [];

                  return DropdownButtonFormField<int>(
                    value: destinations.isEmpty ? null : destination,
                    items: List.generate(destinations.length, (index) {
                      final destination = destinations[index];
                      return DropdownMenuItem(
                        value: destination.id,
                        child: Text(
                          [
                            destination.country.byLocale(languageCode),
                            destination.city.byLocale(languageCode),
                          ].join(', '),
                          softWrap: false,
                          overflow: TextOverflow.fade,
                        ),
                      );
                    }),
                    onChanged: (value) => _destinationNotifier.value = value,
                    isExpanded: true,
                    decoration: InputDecoration(
                      hintText: localizations.selectDestinationFieldHint,
                      suffixIcon:
                          destination == null
                              ? null
                              : IconButton(
                                onPressed: () => _destinationNotifier.value = null,
                                icon: const SvgIcon(SvgIcons.close),
                              ),
                    ),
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
