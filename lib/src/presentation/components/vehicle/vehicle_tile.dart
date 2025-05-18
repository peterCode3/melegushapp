import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/resources/assets.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

class VehicleTile extends StatelessWidget {
  const VehicleTile({super.key, required this.vehicleData, this.onPressed});

  final LogisticVehicleData vehicleData;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final languageCode = context.locale.languageCode;
    final localizations = context.localizations;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.all(Spacing.medium),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Spacing.medium,
            children: [
              Row(
                spacing: Spacing.small,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Flexible(
                    child: Column(
                      spacing: Spacing.xSmall,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${vehicleData.manufacturer} - ${vehicleData.model}',
                          style: textTheme.titleMedium?.copyWith(color: colorScheme.primary),
                        ),
                        if (vehicleData.characteristics?.color != null)
                          Text(
                            '${vehicleData.characteristics?.color}, ${vehicleData.characteristics?.year}',
                            style: textTheme.bodySmall,
                          ),
                      ],
                    ),
                  ),
                  if (vehicleData.destination != null)
                    Row(
                      spacing: Spacing.small,
                      children: [
                        Material(
                          borderRadius: ShapeBorderRadius.extraSmall / 2,
                          clipBehavior: Clip.antiAlias,
                          child: Builder(
                            builder: (context) {
                              final fileUrl = vehicleData.destination?.icon?.file;

                              if (fileUrl == null) return const Text('-');
                              if (fileUrl.endsWith('svg')) {
                                return SvgPicture.network(fileUrl, fit: BoxFit.cover, height: 32);
                              }

                              return NetworkImageBuilder(
                                imageUrl: fileUrl,
                                fit: BoxFit.cover,
                                width: 24,
                                placeholderBuilder: (context) => const CommonShimmer(child: Material()),
                              );
                            },
                          ),
                        ),
                        Text(
                          vehicleData.destination!.country.byLocale(languageCode),
                          style: textTheme.labelMedium?.copyWith(color: colorScheme.onPrimaryContainer),
                        ),
                      ],
                    ),
                ],
              ),
              if (vehicleData.customer != null)
                Row(
                  spacing: Spacing.small,
                  children: [const SvgIcon(SvgIcons.user), Flexible(child: Text(vehicleData.customer!.fullName))],
                ),
              Material(
                type: MaterialType.transparency,
                shape: RoundedRectangleBorder(
                  borderRadius: ShapeBorderRadius.medium,
                  side: BorderSide(color: colorScheme.primary.withAlpha(200)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(Spacing.medium),
                  child: Text(
                    '${localizations.vinNoLabel} : ${vehicleData.vin}',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: colorScheme.primary.withAlpha(200)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
