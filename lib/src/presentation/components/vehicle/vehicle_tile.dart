import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/utils/utils.dart';

class VehicleTile extends StatelessWidget {
  const VehicleTile({super.key, required this.vehicleData, this.onPressed});

  final LogisticVehicleData vehicleData;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme) = context.theme;
    final localizations = context.localizations;
    final languageCode = context.locale.languageCode;

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: Shapes.medium.copyWith(side: BorderSide(color: colorScheme.outline)),
      child: ListTile(
        onTap: onPressed,
        title: Text.rich(
          TextSpan(
            children: [
              TextSpan(text: vehicleData.manufacturer),
              if (vehicleData.characteristics?.color != null) ...[
                const TextSpan(text: ' - '),
                TextSpan(text: '${vehicleData.characteristics?.color}, ${vehicleData.characteristics?.year}'),
              ],
            ],
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${localizations.vinLabel} : ${vehicleData.vin}'),
            if (vehicleData.customer != null)
              Text('${localizations.customerLabel} : ${vehicleData.customer!.fullName}'),
            if (vehicleData.destination != null)
              Text(
                '${localizations.destinationsLabel} : ${vehicleData.destination!.country.byLocale(languageCode)}, '
                '${vehicleData.destination!.city.byLocale(languageCode)}',
              ),
          ],
        ),
      ),
    );
  }
}
