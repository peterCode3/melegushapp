import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

class VehicleSelectionCard extends StatelessWidget {
  const VehicleSelectionCard({super.key, required this.vehicles, required this.onAddVehicle, required this.onRemove});

  final List<LogisticVehicleData> vehicles;
  final VoidCallback onAddVehicle;
  final ValueSetter<int> onRemove;

  @override
  Widget build(BuildContext context) {
    final languageCode = context.locale.languageCode;
    final ThemeData(:colorScheme) = context.theme;
    final localizations = context.localizations;

    return Card(
      child: Column(
        children: [
          ListTile(title: Text(localizations.vehicleListTitle)),
          const Divider(),
          if (vehicles.isEmpty)
            Padding(
              padding: const EdgeInsets.all(Spacing.normal),
              child: Text(localizations.emptyVehiclesMessage, style: TextStyle(color: colorScheme.onSurfaceVariant)),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: vehicles.length,
              padding: const EdgeInsets.all(Spacing.normal),
              separatorBuilder: (context, index) => const Gap(Spacing.small),
              itemBuilder: (context, index) {
                final vehicle = vehicles[index];

                return Card(
                  clipBehavior: Clip.antiAlias,
                  color: colorScheme.surfaceContainerHigh,
                  shape: Shapes.medium.copyWith(side: BorderSide(color: colorScheme.outline)),
                  child: ListTile(
                    contentPadding: const EdgeInsetsDirectional.only(start: Spacing.medium),
                    title: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: vehicle.manufacturer),
                          if (vehicle.characteristics?.color != null) ...[
                            const TextSpan(text: ' - '),
                            TextSpan(text: '${vehicle.characteristics?.color}, ${vehicle.characteristics?.year}'),
                          ],
                        ],
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('VIN : ${vehicle.vin}'),
                        if (vehicle.customer != null) Text('Customer : ${vehicle.customer!.fullName}'),
                        if (vehicle.destination != null)
                          Text(
                            'Destinations : ${vehicle.destination!.country.byLocale(languageCode)}, '
                            '${vehicle.destination!.city.byLocale(languageCode)}',
                          ),
                      ],
                    ),
                    trailing: DeleteIconButton(onPressed: () => onRemove(index)),
                  ),
                );
              },
            ),
          const Divider(),
          TextButton.icon(
            onPressed: onAddVehicle,
            icon: const SvgIcon(SvgIcons.add),
            label: Text(localizations.addVehicleButtonLabel),
          ),
        ],
      ),
    );
  }
}
