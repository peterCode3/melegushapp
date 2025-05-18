part of '../vehicle_detail_screen.dart';

class _VehicleCharacteristics extends StatelessWidget {
  const _VehicleCharacteristics({required this.data});

  final LogisticVehicleData data;

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final localizations = context.localizations;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.normal),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Spacing.medium,
        children: [
          Text(localizations.vehicleCharacteristicsTitle, style: textTheme.titleMedium),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: Spacing.small,
            children: [
              Expanded(
                child: _CharacteristicsCard(
                  icon: SvgIcons.vehicleModelYear,
                  label: localizations.modelYearLabel,
                  value: data.characteristics?.year ?? '-',
                ),
              ),
              Expanded(
                child: _CharacteristicsCard(
                  icon: SvgIcons.vehicleColor,
                  label: localizations.colorLabel,
                  value: data.characteristics?.color ?? '-',
                ),
              ),
              Expanded(
                child: _CharacteristicsCard(
                  icon: SvgIcons.vehicleType,
                  label: localizations.hybridLabel,
                  value: data.isHybrid ? localizations.yesLabel : localizations.noLabel,
                ),
              ),
              Expanded(
                child: _CharacteristicsCard(
                  icon: SvgIcons.vehicleBuyer,
                  label: localizations.buyerIdLabel,
                  value: data.characteristics?.buyerId ?? '-',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CharacteristicsCard extends StatelessWidget {
  const _CharacteristicsCard({required this.icon, required this.label, required this.value});

  final String icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;

    return Card(
      shape: Shapes.small,
      color: Color.alphaBlend(colorScheme.primaryContainer.withAlpha(80), colorScheme.surfaceContainerLowest),
      child: Padding(
        padding: const EdgeInsets.all(Spacing.small),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 96),
          child: Column(
            spacing: Spacing.small,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Material(
                shape: CircleBorder(side: BorderSide(color: colorScheme.primaryContainer, width: 1.5)),
                child: Container(
                  margin: const EdgeInsets.all(Spacing.xSmall),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [colorScheme.primary.withValues(alpha: 0.08), colorScheme.primary.withValues(alpha: 0.3)],
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                    ),
                  ),
                  padding: const EdgeInsets.all(Spacing.small),
                  child: CircleAvatar(
                    radius: 16,
                    backgroundColor: colorScheme.surfaceContainerLowest,
                    child: SvgIcon(icon, color: colorScheme.onPrimaryContainer, size: 20),
                  ),
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  spacing: Spacing.xSmall,
                  children: [
                    Text(label, style: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500)),
                    Text(value, style: textTheme.bodySmall?.copyWith(fontSize: 10)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
