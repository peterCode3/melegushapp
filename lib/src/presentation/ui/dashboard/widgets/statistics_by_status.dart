import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/utils/utils.dart';

class StatisticsByStatusView extends StatelessWidget {
  const StatisticsByStatusView({super.key, required this.data});

  final StatusesWithVehicleCount data;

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
            title: const Text('Statistics by status'),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Spacing.medium, Spacing.none, Spacing.medium, Spacing.medium),
            child: PaginationDataTable(
              loading: false,
              maxRowHeight: 48,
              minRowHeight: 48,
              columns: [const PaginationDataColumn(label: 'Status'), const PaginationDataColumn(label: 'Count')],
              rows: List.generate(data.statuses.length, (index) {
                return PaginationDataRow(
                  children: [
                    PaginationDataCell(label: data.statuses[index].name.byLocale(languageCode)),
                    PaginationDataCell(label: '${data.statuses[index].vehicleCount} pcs.'),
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
