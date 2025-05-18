import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

import 'logic/task_detail_cubit.dart';

class CustomerVehicleTaskDetailScreen extends StatelessWidget {
  const CustomerVehicleTaskDetailScreen({super.key, required this.id});

  final int id;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return VehicleTaskDetailCubit(id: id, logisticRepository: RepositoryProvider.of(context))..fetch();
      },
      child: const _ShipmentInfoView(),
    );
  }
}

class _ShipmentInfoView extends StatelessWidget {
  const _ShipmentInfoView();

  @override
  Widget build(BuildContext context) {
    final localizations = context.localizations;

    return Scaffold(
      appBar: AppToolbar(title: Text(localizations.taskDetailScreenTitle)),
      body: const _ShipmentInfoContentView(),
    );
  }
}

class _ShipmentInfoContentView extends StatelessWidget {
  const _ShipmentInfoContentView();

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme, :extension) = context.theme;
    final statusColor = extension<StatusColor>()!;
    final localizations = context.localizations;

    final data = context.select<VehicleTaskDetailCubit, LogisticVehicleTaskDetail?>((cubit) => cubit.state.data);
    if (data == null) {
      final loading = context.select<VehicleTaskDetailCubit, bool>((cubit) => cubit.state.loading);
      return Visibility(visible: loading, child: const LoadingIndicator());
    }

    final statusLabel = switch (data.status) {
      LogisticTaskStatus.pending => localizations.taskStatusPending,
      LogisticTaskStatus.inProcess => localizations.taskStatusInProcess,
      LogisticTaskStatus.cancelled => localizations.taskStatusCancelled,
      LogisticTaskStatus.completed => localizations.Completed,
    };

    final effectiveStatusColor = switch (data.status) {
      LogisticTaskStatus.pending => statusColor.pending,
      LogisticTaskStatus.inProcess => statusColor.inProgress,
      LogisticTaskStatus.cancelled => statusColor.warning,
      LogisticTaskStatus.completed => statusColor.success,
    };

    return SingleChildScrollView(
      child: SafeArea(
        minimum: const EdgeInsets.all(Spacing.normal),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: Spacing.normal,
          children: [
            Card(
              color: colorScheme.primary,
              child: Padding(
                padding: const EdgeInsets.all(Spacing.medium),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: Spacing.medium,
                  children: [
                    Row(
                      spacing: Spacing.small,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            spacing: Spacing.xSmall,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${localizations.idColumnLabel}: ${data.id}',
                                style: textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onPrimary,
                                  fontFeatures: [const FontFeature.tabularFigures()],
                                ),
                              ),
                              Text(
                                data.taskType.name,
                                style: textTheme.titleMedium?.copyWith(color: colorScheme.onPrimary),
                              ),
                              Text(data.note, style: textTheme.bodySmall?.copyWith(color: colorScheme.onPrimary)),
                            ],
                          ),
                        ),
                        Material(
                          shape: const StadiumBorder(),
                          color: Color.alphaBlend(
                            effectiveStatusColor.withAlpha(50),
                            colorScheme.surfaceContainerLowest,
                          ),
                          textStyle: textTheme.labelMedium,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: Spacing.medium, vertical: Spacing.small),
                            child: Text(statusLabel, style: TextStyle(color: effectiveStatusColor)),
                          ),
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
                              SvgIcon(SvgIcons.calendar, size: 16, color: colorScheme.onPrimary),
                              Text(
                                data.createdAt?.toLocalString(AppConstants.localDateFormat) ?? '-',
                                style: textTheme.bodySmall?.copyWith(color: colorScheme.onPrimary),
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
                              SvgIcon(SvgIcons.clock, size: 16, color: colorScheme.onPrimary),
                              Text(
                                data.createdAt?.toLocalString(AppConstants.localTimeFormat) ?? '-',
                                style: textTheme.bodySmall?.copyWith(color: colorScheme.onPrimary),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const Divider(),
            Text(localizations.vehicleInformationTitle, style: textTheme.bodyLarge),
            VehicleTile(
              vehicleData: data.vehicle,
              onPressed: () {
                context.push('/customer/vehicle/detail/${data.vehicle.id}', extra: {'vehicleData': data.vehicle});
              },
            ),
          ],
        ),
      ),
    );
  }
}
