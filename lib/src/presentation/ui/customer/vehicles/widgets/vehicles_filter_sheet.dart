import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/resources/assets.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

import '../logic/vehicle_list_state.dart';

class CustomerLogisticVehiclesFilterSheet extends StatefulWidget {
  const CustomerLogisticVehiclesFilterSheet({
    super.key,
    required this.filter,
    required this.hasFilter,
    this.filterData,
  });

  final CustomerLogisticVehiclesFilter? filter;
  final LogisticVehicleFilterData? filterData;
  final bool hasFilter;

  @override
  State<CustomerLogisticVehiclesFilterSheet> createState() => _CustomerLogisticVehiclesFilterSheetState();
}

class _CustomerLogisticVehiclesFilterSheetState extends State<CustomerLogisticVehiclesFilterSheet> {
  late final ValueNotifier<int?> _destinationNotifier;
  late final ValueNotifier<int?> _statusNotifier;

  @override
  void initState() {
    super.initState();
    _destinationNotifier = ValueNotifier(widget.filter?.destination);
    _statusNotifier = ValueNotifier(widget.filter?.status);
  }

  @override
  void dispose() {
    _destinationNotifier.dispose();
    _statusNotifier.dispose();
    super.dispose();
  }

  void _onCancel() {
    context.navigator.pop();
  }

  void _onClearFilters() {
    context.navigator.pop(const CustomerLogisticVehiclesFilter());
  }

  void _onApply() {
    context.navigator.pop(
      CustomerLogisticVehiclesFilter(status: _statusNotifier.value, destination: _destinationNotifier.value),
    );
  }

  @override
  Widget build(BuildContext context) {
    final languageCode = context.locale.languageCode;
    final localizations = context.localizations;

    return BottomSheetLayout(
      header: const BottomSheetHeader(title: Text("Filters")),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(Spacing.normal),
              child: ValueListenableBuilder(
                valueListenable: _statusNotifier,
                builder: (context, status, _) {
                  final statuses = widget.filterData?.status ?? [];

                  return InputFieldDecoration(
                    labelText: localizations.statusFilterTitle,
                    child: DropdownButtonFormField<int>(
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
                      borderRadius: ShapeBorderRadius.small,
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
                    ),
                  );
                },
              ),
            ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.all(Spacing.normal),
              child: ValueListenableBuilder(
                valueListenable: _destinationNotifier,
                builder: (context, destination, _) {
                  final destinations = widget.filterData?.destination ?? [];

                  return InputFieldDecoration(
                    labelText: localizations.destinationFilterTitle,
                    child: DropdownButtonFormField<int>(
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
                      borderRadius: ShapeBorderRadius.small,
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
