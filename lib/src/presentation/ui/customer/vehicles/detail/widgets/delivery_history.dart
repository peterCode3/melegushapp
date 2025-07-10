part of '../vehicle_detail_screen.dart';

class _DeliveryHistoryTile extends StatelessWidget {
  const _DeliveryHistoryTile({required this.data});

  final LogisticVehicleData data;

  void _showDeliveryHistory(BuildContext context) {
    context.navigator.push(MaterialPageRoute<void>(builder: (context) => _DeliveryHistoryView(data: data)));
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme, :extension) = context.theme;
    final statusColor = extension<StatusColor>()!;
    final localizations = context.localizations;

    return SafeArea(
      top: false,
      bottom: false,
      minimum: const EdgeInsets.symmetric(horizontal: Spacing.normal),
      child: ListTile(
        shape: Shapes.small,
        tileColor: statusColor.pending.withAlpha(40),
        textColor: statusColor.pending,
        contentPadding: const EdgeInsetsDirectional.fromSTEB(
          Spacing.normal,
          Spacing.xSmall,
          Spacing.xSmall,
          Spacing.xSmall,
        ),
        leading: Card(
          color: colorScheme.surfaceContainerLowest,
          shape: Shapes.small,
          child: Padding(
            padding: const EdgeInsets.all(Spacing.small),
            child: SvgIcon(SvgIcons.clock, color: statusColor.pending),
          ),
        ),
        title: Text(localizations.deliveryHistoryTitle),
        trailing: TextButton(
          style: TextButton.styleFrom(foregroundColor: Color.alphaBlend(Colors.black45, statusColor.pending)),
          onPressed: () => _showDeliveryHistory(context),
          child: Text(localizations.viewDetailsButtonLabel),
        ),
      ),
    );
  }
}

class _DeliveryHistoryView extends StatelessWidget {
  const _DeliveryHistoryView({required this.data});

  final LogisticVehicleData data;

  @override
  Widget build(BuildContext context) {
    final localizations = context.localizations;

    return Scaffold(
      appBar: AppToolbar(title: Text(localizations.deliveryHistoryScreenTitle)),
      body: Scrollbar(
        child: ListView.separated(
          padding: const EdgeInsets.all(Spacing.normal) + EdgeInsets.only(bottom: context.mediaQueryPadding.bottom),
          itemCount: data.history.length,
          separatorBuilder: (context, index) => const Gap(Spacing.medium),
          itemBuilder: (context, index) {
            final item = data.history[index];
            return _DeliveryHistoryItemView(data: item);
          },
        ),
      ),
    );
  }
}

class _DeliveryHistoryItemView extends StatelessWidget {
  const _DeliveryHistoryItemView({required this.data});

  final LogisticVehicleHistory data;

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme, :extension) = context.theme;
    final statusColor = extension<StatusColor>()!;
    final languageCode = context.locale.languageCode;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.medium),
        child: Column(
          spacing: Spacing.medium,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  data.status?.name.byLocale(languageCode) ?? '-',
                  style: textTheme.titleMedium?.copyWith(color: colorScheme.primary),
                ),
                if (data.status?.statusType != null)
                  Builder(
                    builder: (context) {
                      Color color = switch (data.status?.statusType) {
                        'initial' => statusColor.pending,
                        'complete' || 'handed_over' => statusColor.success,
                        _ => statusColor.inProgress,
                      };

                      return Material(
                        shape: const StadiumBorder(),
                        color: Color.alphaBlend(color.withAlpha(50), colorScheme.surfaceContainerLowest),
                        textStyle: textTheme.labelMedium,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: Spacing.medium, vertical: Spacing.small),
                          child: Text(
                            DeliveryStatusTypeWrapper(data.status?.statusType ?? '').getLabel(context),
                            style: TextStyle(color: color),
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),

            Wrap(
              spacing: Spacing.medium,
              runSpacing: Spacing.medium,
              children: [
                Container(
                  decoration: BoxDecoration(
                    borderRadius: ShapeBorderRadius.small,
                    border: Border.all(color: colorScheme.outline),
                  ),
                  padding: const EdgeInsets.all(Spacing.small),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: Spacing.xSmall,
                    children: [
                      SvgIcon(SvgIcons.calendar, size: 16, color: colorScheme.onSurfaceVariant),
                      Text(
                        data.datetime?.toLocalString(AppConstants.localDateFormat) ?? '-',
                        style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    borderRadius: ShapeBorderRadius.small,
                    border: Border.all(color: colorScheme.outline),
                  ),
                  padding: const EdgeInsets.all(Spacing.small),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: Spacing.xSmall,
                    children: [
                      SvgIcon(SvgIcons.clock, size: 16, color: colorScheme.onSurfaceVariant),
                      Text(
                        data.datetime?.toLocalString(AppConstants.localTimeFormat) ?? '-',
                        style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
