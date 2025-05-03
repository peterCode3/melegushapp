import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/utils.dart';

class StatisticsByDestinationsView extends StatelessWidget {
  const StatisticsByDestinationsView({super.key, required this.data});

  final VehiclesByDestination data;

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme, :statusColor) = context.theme;
    final languageCode = context.locale.languageCode;
    final localizations = context.localizations;

    final baseUrl = DependencyHelper.instance.get<AppEnvironment>().apiBaseUrl;

    return Card(
      color: colorScheme.surfaceContainer,
      child: Column(
        children: [
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: Spacing.medium),
            titleTextStyle: textTheme.titleLarge,
            title: Text(localizations.statisticsByDestinationsTitle),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Spacing.medium, Spacing.none, Spacing.medium, Spacing.medium),
            child: PaginationDataTable(
              loading: false,
              maxRowHeight: 48,
              minRowHeight: 48,
              columns: [
                PaginationDataColumn(label: localizations.destinationColumnLabel, maxWidth: 240),
                PaginationDataColumn(label: localizations.notDeliveredColumnLabel, maxWidth: 84),
                PaginationDataColumn(label: localizations.deliveredColumnLabel, maxWidth: 84),
                PaginationDataColumn(label: localizations.totalQuantityColumnLabel, maxWidth: 84),
              ],
              rows: List.generate(data.destinations.length, (index) {
                final destination = data.destinations[index];

                return PaginationDataRow(
                  children: [
                    PaginationDataCell(
                      child: Row(
                        spacing: Spacing.small,
                        children: [
                          Builder(
                            builder: (context) {
                              String? fileUrl = destination.icon?.file;

                              if (fileUrl == null) {
                                return const Text('-');
                              }

                              fileUrl = baseUrl + fileUrl;
                              if (fileUrl.endsWith('svg')) {
                                return SvgPicture.network(fileUrl, fit: BoxFit.cover, height: 32);
                              }

                              return NetworkImageBuilder(
                                imageUrl: fileUrl,
                                fit: BoxFit.cover,
                                height: 32,
                                placeholderBuilder: (context) => const CommonShimmer(child: Material()),
                              );
                            },
                          ),
                          Expanded(
                            child: Text(
                              [
                                destination.country.byLocale(languageCode),
                                destination.city.byLocale(languageCode),
                              ].join(', '),
                            ),
                          ),
                        ],
                      ),
                    ),
                    PaginationDataCell(
                      child: Text(
                        '${destination.notDelivered} ${localizations.piecesUnit}',
                        style: TextStyle(color: statusColor.inProgress),
                      ),
                    ),
                    PaginationDataCell(
                      child: Text(
                        '${destination.delivered} ${localizations.piecesUnit}',
                        style: TextStyle(color: statusColor.success),
                      ),
                    ),
                    PaginationDataCell(
                      child: Text(
                        '${destination.total} ${localizations.piecesUnit}',
                        style: TextStyle(color: colorScheme.secondary),
                      ),
                    ),
                  ],
                );
              }),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Spacing.medium, Spacing.normal, Spacing.medium, Spacing.medium),
            child: _StatisticsChart(data: data),
          ),
        ],
      ),
    );
  }
}

class _StatisticsChart extends StatefulWidget {
  const _StatisticsChart({required this.data});

  final VehiclesByDestination data;

  @override
  State<_StatisticsChart> createState() => _StatisticsChartState();
}

class _StatisticsChartState extends State<_StatisticsChart> {
  int touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme, :statusColor) = context.theme;
    final languageCode = context.locale.languageCode;
    final localizations = context.localizations;

    double maxValue = widget.data.destinations.fold(0.0, (previousValue, element) {
      if (element.delivered > element.notDelivered) {
        if (element.delivered > previousValue) return element.delivered.toDouble();
      } else {
        if (element.notDelivered > previousValue) return element.delivered.toDouble();
        return element.notDelivered.toDouble();
      }
      return previousValue;
    });
    if (maxValue < 10) maxValue = 10;

    return SizedBox(
      height: 320,
      child: BarChart(
        BarChartData(
          maxY: maxValue,
          minY: 0,
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (_) => colorScheme.surfaceContainerHighest,
              tooltipHorizontalAlignment: FLHorizontalAlignment.right,
              tooltipMargin: -10,
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                if (groupIndex == touchedIndex) {
                  final destination = widget.data.destinations[group.x.toInt()];
                  return BarTooltipItem(
                    '${destination.country.byLocale(languageCode)}'
                    '\n${localizations.deliveredLabel}: ${destination.delivered}'
                    '\n${localizations.notDeliveredLabel}: ${destination.notDelivered}',
                    TextStyle(color: colorScheme.onSurface, fontSize: 12),
                    textAlign: TextAlign.start,
                  );
                }
                return null;
              },
            ),
            touchCallback: (event, barTouchResponse) {
              setState(() {
                if (!event.isInterestedForInteractions || barTouchResponse == null || barTouchResponse.spot == null) {
                  touchedIndex = -1;
                  return;
                }
                touchedIndex = barTouchResponse.spot!.touchedBarGroupIndex;
              });
            },
          ),
          titlesData: FlTitlesData(
            show: true,
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 48,
                maxIncluded: false,
                interval: (10 / maxValue).clamp(1, 1000),
                getTitlesWidget: (value, meta) {
                  return SideTitleWidget(space: 16, meta: meta, child: Text((value + 1).round().toString()));
                },
              ),
            ),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 4,
                getTitlesWidget: (value, meta) {
                  return CircleAvatar(radius: 4, backgroundColor: colorScheme.onSurface);
                },
              ),
            ),
          ),
          borderData: FlBorderData(
            show: true,
            border: Border(
              bottom: BorderSide(color: colorScheme.outline, width: 1),
              left: BorderSide(color: colorScheme.outline, width: 1),
            ),
          ),
          barGroups: List.generate(widget.data.destinations.length, (index) {
            final customer = widget.data.destinations[index];

            return BarChartGroupData(
              x: index,
              barRods: [
                BarChartRodData(toY: customer.delivered.toDouble(), color: statusColor.success),
                BarChartRodData(toY: customer.notDelivered.toDouble(), color: statusColor.inProgress),
              ],
              showingTooltipIndicators: [],
            );
          }),
          gridData: const FlGridData(show: true, drawHorizontalLine: true, drawVerticalLine: false),
          alignment: BarChartAlignment.spaceAround,
        ),
      ),
    );
  }
}
