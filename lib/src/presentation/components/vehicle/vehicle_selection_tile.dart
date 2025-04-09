import 'package:flutter/material.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/utils/utils.dart';

class VehicleSelectionTile extends StatelessWidget {
  const VehicleSelectionTile({super.key, required this.vehicleData, required this.onPressed});

  final LogisticVehicleData vehicleData;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final languageCode = context.locale.languageCode;

    return Card(
      clipBehavior: Clip.antiAlias,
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
            Text('VIN : ${vehicleData.vin}'),
            if (vehicleData.customer != null) Text('Customer : ${vehicleData.customer!.fullName}'),
            if (vehicleData.destination != null)
              Text(
                'Destinations : ${vehicleData.destination!.country.byLocale(languageCode)}, '
                '${vehicleData.destination!.city.byLocale(languageCode)}',
              ),
          ],
        ),
      ),
    );
  }
}
