part of '../dashboard_view.dart';

class _StatisticsCard extends StatefulWidget {
  const _StatisticsCard();

  @override
  State<_StatisticsCard> createState() => _StatisticsCardState();
}

class _StatisticsCardState extends State<_StatisticsCard> {
  int _selected = 0;

  void _onSelectedChanged(int index) {
    if (_selected == index) return;
    setState(() => _selected = index);
  }

  @override
  Widget build(BuildContext context) {
    final data = context.select<DashboardCubit, DashboardData?>((bloc) => bloc.state.data);
    if (data == null) {
      final loading = context.select<DashboardCubit, bool>((bloc) => bloc.state.loading);
      if (loading) {
        return Card(
          shape: Shapes.medium,
          elevation: 4,
          child: Container(
            constraints: const BoxConstraints(minHeight: 240),
            alignment: Alignment.center,
            child: const LoadingIndicator(),
          ),
        );
      }
      return const SizedBox.shrink();
    }

    final localizations = context.localizations;

    return Card(
      shape: Shapes.medium,
      elevation: 4,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(title: Text(localizations.statisticsTitle)),
          Padding(
            padding: const EdgeInsets.fromLTRB(Spacing.normal, Spacing.none, Spacing.normal, Spacing.medium),
            child: Wrap(
              spacing: Spacing.small,
              runSpacing: Spacing.small,
              children: [
                _StatisticsSelectionChip(
                  label: localizations.availableCarsLabel,
                  selected: _selected == 0,
                  onPressed: () => _onSelectedChanged(0),
                ),
                _StatisticsSelectionChip(
                  label: localizations.customerFinanceLabel,
                  selected: _selected == 1,
                  onPressed: () => _onSelectedChanged(1),
                ),
              ],
            ),
          ),
          if (_selected == 0) _AvailableCarsStatistics(data: data.statusesWithVehicleCount),
          if (_selected == 1) _CustomerFinanceStatistics(data: data.userFinances),
        ],
      ),
    );
  }
}

class _StatisticsSelectionChip extends StatelessWidget {
  const _StatisticsSelectionChip({required this.label, required this.selected, required this.onPressed});

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;

    final foregroundColor = selected ? colorScheme.onPrimaryContainer : colorScheme.onSurfaceVariant;
    final backgroundColor = selected ? colorScheme.primaryContainer : Colors.transparent;

    final borderSide =
        selected
            ? BorderSide.none
            : BorderSide(color: colorScheme.outlineVariant, width: 1, strokeAlign: BorderSide.strokeAlignInside);

    return Material(
      color: backgroundColor,
      shape: StadiumBorder(side: borderSide),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Spacing.medium, vertical: Spacing.small),
          child: Text(label, style: textTheme.labelMedium?.copyWith(color: foregroundColor)),
        ),
      ),
    );
  }
}

class _AvailableCarsStatistics extends StatefulWidget {
  const _AvailableCarsStatistics({required this.data});

  final StatusesWithVehicleCount data;

  @override
  State<_AvailableCarsStatistics> createState() => _AvailableCarsStatisticsState();
}

class _AvailableCarsStatisticsState extends State<_AvailableCarsStatistics> {
  int _touchIndex = -1;

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final languageCode = context.locale.languageCode;
    final localizations = context.localizations;

    return Padding(
      padding: const EdgeInsets.all(Spacing.normal),
      child: Column(
        spacing: Spacing.normal,
        children: [
          SizedBox(
            height: 200,
            child: LayoutBuilder(
              builder: (context, constraints) {
                double centerSpaceRadius = (constraints.smallest.shortestSide / 2).clamp(60, 100);

                return PieChart(
                  key: const ValueKey('available_car'),
                  PieChartData(
                    pieTouchData: PieTouchData(
                      enabled: true,
                      touchCallback: (event, pieTouchResponse) {
                        setState(() {
                          if (!event.isInterestedForInteractions ||
                              pieTouchResponse == null ||
                              pieTouchResponse.touchedSection == null) {
                            _touchIndex = -1;
                            return;
                          }
                          _touchIndex = pieTouchResponse.touchedSection!.touchedSectionIndex;
                        });
                      },
                    ),
                    borderData: FlBorderData(show: false),
                    sectionsSpace: 4,
                    centerSpaceRadius: centerSpaceRadius,
                    sections: List.generate(widget.data.statuses.length, (index) {
                      final status = widget.data.statuses[index];

                      final color = Color.alphaBlend(
                        Colors.primaries[index % Colors.primaries.length].withValues(alpha: 0.75),
                        colorScheme.onSurface,
                      );

                      return PieChartSectionData(
                        color: color,
                        value: status.vehicleCount.toDouble(),
                        radius: 30,
                        showTitle: false,
                        badgeWidget:
                            _touchIndex == index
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
          ),

          Column(
            spacing: Spacing.small,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: List.generate(widget.data.statuses.length, (index) {
              final status = widget.data.statuses[index];

              final color = Color.alphaBlend(
                Colors.primaries[index % Colors.primaries.length].withValues(alpha: 0.75),
                colorScheme.onSurface,
              );

              return _StatisticsTile(
                color: color,
                title: status.name.byLocale(languageCode),
                value: '${status.vehicleCount} ${localizations.piecesUnit}',
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _CustomerFinanceStatistics extends StatelessWidget {
  const _CustomerFinanceStatistics({required this.data});

  final List<CustomerFinance> data;

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme, :extension) = context.theme;
    final statusColor = extension<StatusColor>()!;
    final localizations = context.localizations;

    return Padding(
      padding: const EdgeInsets.all(Spacing.normal),
      child: Column(
        spacing: Spacing.normal,
        children: [
          SizedBox(
            height: 200,
            child: LayoutBuilder(
              builder: (context, constraints) {
                double centerSpaceRadius = (constraints.smallest.shortestSide / 2).clamp(60, 100);

                return PieChart(
                  key: const ValueKey('customer_finance'),
                  PieChartData(
                    startDegreeOffset: -90,
                    pieTouchData: PieTouchData(enabled: false),
                    borderData: FlBorderData(show: false),
                    sectionsSpace: 4,
                    centerSpaceRadius: centerSpaceRadius,
                    sections: [
                      PieChartSectionData(
                        color: statusColor.success,
                        value: data.first.totalPaidInvoiceAmount.toDouble(),
                        radius: 30,
                        title: localizations.paidLabel,
                        titleStyle: TextStyle(color: statusColor.success),
                        titlePositionPercentageOffset: 2,
                      ),
                      PieChartSectionData(
                        color: statusColor.inProgress,
                        value: data.first.totalUnpaidInvoiceAmount.toDouble(),
                        radius: 30,
                        title: localizations.unpaidLabel,
                        titleStyle: TextStyle(color: statusColor.warning),
                        titlePositionPercentageOffset: 2,
                      ),
                      PieChartSectionData(
                        color: statusColor.pending,
                        value: data.first.balance.abs().toDouble(),
                        radius: 30,
                        title: localizations.balanceLabel,
                        titleStyle: TextStyle(color: statusColor.pending),
                        titlePositionPercentageOffset: 2,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Column(
            spacing: Spacing.small,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _StatisticsTile(
                color: statusColor.success,
                title: localizations.paidLabel,
                value: '\$${data.first.totalPaidInvoiceAmount.toStringAsFixed(2)}',
              ),
              _StatisticsTile(
                color: statusColor.inProgress,
                title: localizations.unpaidLabel,
                value: '\$${data.first.totalUnpaidInvoiceAmount.toStringAsFixed(2)}',
              ),
              _StatisticsTile(
                color: statusColor.pending,
                title: localizations.balanceLabel,
                value: '\$${data.first.balance.toStringAsFixed(2)}',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatisticsTile extends StatelessWidget {
  const _StatisticsTile({required this.color, required this.title, required this.value});

  final Color color;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      spacing: Spacing.small,
      children: [
        Material(
          color: color,
          shape: RoundedRectangleBorder(borderRadius: ShapeBorderRadius.extraSmall / 2),
          child: const SizedBox(height: 40, width: Spacing.small),
        ),
        Expanded(child: Text(title, style: TextStyle(color: color))),
        Text(value, style: TextStyle(color: color)),
      ],
    );
  }
}
