import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/data/model/shipment/shipment_model.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/logic/shipment_detail.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

class CustomerShipmentDetailScreen extends StatelessWidget {
  const CustomerShipmentDetailScreen({super.key, required this.id, this.shipmentData});

  final int id;
  final ShipmentData? shipmentData;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return ShipmentDetailCubit(
          id: id,
          initialShipmentData: shipmentData,
          shipmentRepository: RepositoryProvider.of(context),
        )..fetch();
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
      appBar: AppToolbar(title: Text(localizations.shipmentDetailsScreenTitle)),
      body: const _ShipmentInfoContentView(),
    );
  }
}

class _ShipmentInfoContentView extends StatelessWidget {
  const _ShipmentInfoContentView();

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme, :extension) = context.theme;
    final localizations = context.localizations;
    final languageCode = context.locale.languageCode;

    final data = context.select<ShipmentDetailCubit, ShipmentData?>((cubit) => cubit.state.data);
    if (data == null) {
      final loading = context.select<ShipmentDetailCubit, bool>((cubit) => cubit.state.loading);
      return Visibility(visible: loading, child: const LoadingIndicator());
    }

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
                                data.shipmentType.name.byLocale(languageCode),
                                style: textTheme.titleMedium?.copyWith(color: colorScheme.onPrimary),
                              ),
                              Text(
                                data.company?.name ?? '-',
                                style: textTheme.bodySmall?.copyWith(color: colorScheme.onPrimary),
                              ),
                            ],
                          ),
                        ),
                        Material(
                          shape: const StadiumBorder(),
                          color: colorScheme.primaryContainer,
                          textStyle: textTheme.labelMedium,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: Spacing.medium, vertical: Spacing.small),
                            child: Text(
                              data.completed ? localizations.completedStatusLabel : localizations.inProgressStatusLabel,
                              style: TextStyle(color: colorScheme.onPrimaryContainer),
                            ),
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
                                data.datetime.toLocalString(AppConstants.localDateFormat),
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
                                data.datetime.toLocalString(AppConstants.localTimeFormat),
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
            if (data.vehicles.isNotEmpty) ...[
              Text(localizations.vehicleInformationTitle, style: textTheme.bodyLarge),
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                itemCount: data.vehicles.length,
                separatorBuilder: (context, index) => const Gap(Spacing.small),
                itemBuilder: (context, index) {
                  final vehicleData = data.vehicles[index].vehicle;
                  return VehicleTile(
                    vehicleData: vehicleData,
                    onPressed: () {
                      context.push('/customer/vehicle/detail/${vehicleData.id}', extra: {'vehicleData': vehicleData});
                    },
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
