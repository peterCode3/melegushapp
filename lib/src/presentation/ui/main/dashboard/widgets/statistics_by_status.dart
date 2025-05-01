import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/utils/utils.dart';

class StatisticsByStatusView extends StatelessWidget {
  const StatisticsByStatusView({super.key, required this.data});

  final StatusesWithVehicleCount data;

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final languageCode = context.locale.languageCode;
    final localizations = context.localizations;

    return Card(
      color: colorScheme.surfaceContainer,
      child: Column(
        children: [
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: Spacing.medium),
            titleTextStyle: textTheme.titleLarge,
            title: Text(localizations.statisticsByStatusTitle),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Spacing.medium, Spacing.none, Spacing.medium, Spacing.medium),
            child: PaginationDataTable(
              loading: false,
              maxRowHeight: 48,
              minRowHeight: 48,
              columns: [
                PaginationDataColumn(label: localizations.statusColumnLabel),
                PaginationDataColumn(label: localizations.countColumnLabel),
              ],
              rows: List.generate(data.statuses.length, (index) {
                return PaginationDataRow(
                  children: [
                    PaginationDataCell(label: data.statuses[index].name.byLocale(languageCode)),
                    PaginationDataCell(label: '${data.statuses[index].vehicleCount} ${localizations.piecesUnit}'),
                  ],
                );
              }),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Spacing.medium, Spacing.none, Spacing.medium, Spacing.medium),
            child: _StatisticsChart(data: data),
          ),
        ],
      ),
    );
  }
}

class _StatisticsChart extends StatefulWidget {
  const _StatisticsChart({required this.data});

  final StatusesWithVehicleCount data;

  @override
  State<_StatisticsChart> createState() => _StatisticsChartState();
}

class _StatisticsChartState extends State<_StatisticsChart> {
  int touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final languageCode = context.locale.languageCode;

    final totalVehicles = widget.data.statuses.fold<int>(
      0,
      (previousValue, element) => previousValue + element.vehicleCount,
    );

    return SizedBox(
      height: 280,
      child: LayoutBuilder(
        builder: (context, constraints) {
          double centerSpaceRadius = ((constraints.smallest.shortestSide - 80) / 2).clamp(40, 60);

          return PieChart(
            PieChartData(
              pieTouchData: PieTouchData(
                enabled: true,
                touchCallback: (event, pieTouchResponse) {
                  setState(() {
                    if (!event.isInterestedForInteractions ||
                        pieTouchResponse == null ||
                        pieTouchResponse.touchedSection == null) {
                      touchedIndex = -1;
                      return;
                    }
                    touchedIndex = pieTouchResponse.touchedSection!.touchedSectionIndex;
                  });
                },
              ),
              borderData: FlBorderData(show: false),
              sectionsSpace: 4,
              centerSpaceRadius: centerSpaceRadius,
              sections: List.generate(widget.data.statuses.length, (index) {
                final status = widget.data.statuses[index];
                double percentage = (status.vehicleCount / totalVehicles) * 100;
                final color = Color.alphaBlend(
                  colorScheme.onSurface.withValues(alpha: 0.25),
                  Colors.accents[index % Colors.accents.length],
                );

                return PieChartSectionData(
                  color: color,
                  value: status.vehicleCount.toDouble(),
                  radius: touchedIndex == index ? 70 : 60,
                  title: '${percentage.toInt()}%',
                  titleStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color),
                  badgeWidget:
                      touchedIndex == index
                          ? Container(
                            decoration: ShapeDecoration(
                              shape: Shapes.small,
                              color: colorScheme.surfaceContainerHighest,
                            ),
                            padding: const EdgeInsets.all(Spacing.small),
                            child: Text(status.name.byLocale(languageCode)),
                          )
                          : null,
                  titlePositionPercentageOffset: 1.5,
                  badgePositionPercentageOffset: 1.5,
                );
              }),
            ),
          );
        },
      ),
    );
  }
}
