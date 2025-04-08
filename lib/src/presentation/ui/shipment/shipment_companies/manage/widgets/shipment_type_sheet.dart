import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/extensions/build_context_extensions.dart';
import 'package:ui_components/ui_components.dart';

class ShipmentTypeSelectionSheet extends StatefulWidget {
  const ShipmentTypeSelectionSheet({super.key, required this.shipmentTypes, required this.selectedTypes});

  final List<ShipmentTypeData> shipmentTypes;
  final List<ShipmentTypeData> selectedTypes;

  @override
  State<ShipmentTypeSelectionSheet> createState() => _ShipmentTypeSelectionSheetState();
}

class _ShipmentTypeSelectionSheetState extends State<ShipmentTypeSelectionSheet> {
  late final ValueNotifier<List<ShipmentTypeData>> _shipmentTypesNotifier;

  @override
  void initState() {
    super.initState();
    _shipmentTypesNotifier = ValueNotifier(widget.selectedTypes);
  }

  @override
  void dispose() {
    _shipmentTypesNotifier.dispose();
    super.dispose();
  }

  void _onShipmentTypeSelected(ShipmentTypeData group) {
    final shipmentTypes = [..._shipmentTypesNotifier.value];
    if (shipmentTypes.any((element) => element.id == group.id)) {
      shipmentTypes.removeWhere((element) => element.id == group.id);
    } else {
      shipmentTypes.add(group);
    }
    _shipmentTypesNotifier.value = shipmentTypes;
  }

  void _onApply() {
    context.navigator.pop(_shipmentTypesNotifier.value);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData(:textTheme, :colorScheme) = context.theme;
    final languageCode = context.locale.languageCode;

    return BottomSheetLayout(
      header: const BottomSheetHeader(title: Text('Select Shipment Types')),
      content: ListView.separated(
        padding: const EdgeInsets.all(Spacing.normal),
        itemCount: widget.shipmentTypes.length,
        separatorBuilder: (context, index) => const Gap(Spacing.small),
        itemBuilder: (context, index) {
          final shipmentType = widget.shipmentTypes[index];

          return ValueListenableBuilder(
            valueListenable: _shipmentTypesNotifier,
            builder: (context, selectedTypes, child) {
              if (selectedTypes.any((element) => element.id == shipmentType.id)) {
                return Card(
                  shape: Shapes.medium.copyWith(side: BorderSide(color: colorScheme.primary, width: 2)),
                  clipBehavior: Clip.antiAlias,
                  child: child,
                );
              }
              return Card(clipBehavior: Clip.antiAlias, child: child!);
            },
            child: ListTile(
              onTap: () => _onShipmentTypeSelected(shipmentType),
              title: Text(shipmentType.name.byLocale(languageCode)),
            ),
          );
        },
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
