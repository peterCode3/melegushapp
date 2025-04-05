import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/utils/utils.dart';

class StatisticsByDestinationsView extends StatelessWidget {
  const StatisticsByDestinationsView({super.key, required this.data});

  final VehiclesByDestination data;

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final languageCode = context.locale.languageCode;

    return Card(
      color: colorScheme.surfaceContainer,
      child: Column(
        children: [
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: Spacing.medium),
            titleTextStyle: textTheme.titleLarge,
            title: const Text('Statistics by Destinations'),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Spacing.medium, Spacing.none, Spacing.medium, Spacing.medium),
            child: PaginationDataTable(
              loading: false,
              maxRowHeight: 48,
              minRowHeight: 48,
              columns: [
                const PaginationDataColumn(label: 'Destination'),
                const PaginationDataColumn(label: 'Not Delivered', maxWidth: 84),
                const PaginationDataColumn(label: 'Delivered', maxWidth: 84),
                const PaginationDataColumn(label: 'Total Quantity', maxWidth: 84),
              ],
              rows: List.generate(data.destinations.length, (index) {
                final destination = data.destinations[index];

                return PaginationDataRow(
                  children: [
                    PaginationDataCell(
                      label: [
                        destination.country.byLocale(languageCode),
                        destination.city.byLocale(languageCode),
                      ].join(', '),
                    ),
                    PaginationDataCell(label: '${destination.notDelivered} pcs.'),
                    PaginationDataCell(label: '${destination.delivered} pcs.'),
                    PaginationDataCell(label: '${destination.total} pcs.'),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
