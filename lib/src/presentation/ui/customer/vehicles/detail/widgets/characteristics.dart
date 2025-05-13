part of '../vehicle_detail_screen.dart';

class _VehicleCharacteristics extends StatelessWidget {
  const _VehicleCharacteristics();

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.normal),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [Text('Vehicle Characteristics', style: textTheme.titleMedium)],
      ),
    );
  }
}

class _CharacteristicsCard extends StatelessWidget {
  const _CharacteristicsCard({super.key, required this.icon, required this.label, required this.value});

  final String icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    return Card(shape: Shapes.small);
  }
}
