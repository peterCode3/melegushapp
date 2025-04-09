import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/data/model/shipment/shipment_model.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

import 'logic/shipment_detail_cubit.dart';

class ViewShipmentScreen extends StatelessWidget {
  const ViewShipmentScreen({super.key, required this.id, this.shipmentData});

  final int id;
  final ShipmentData? shipmentData;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return ShipmentDetailCubit(
          id: id,
          shipmentData: shipmentData,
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
    return Scaffold(
      appBar: AppToolbar(
        title: const Text('Shipment Info'),
        actions: [
          BlocSelector<ShipmentDetailCubit, ShipmentDetailState, ShipmentData?>(
            selector: (state) => state.data,
            builder: (context, data) {
              return Visibility(
                visible: data != null,
                child: IconButton(
                  onPressed: () {
                    context.push('/shipment/shipment/edit/${data!.id}', extra: {'shipmentData': data});
                  },
                  icon: const SvgIcon(SvgIcons.edit),
                ),
              );
            },
          ),
        ],
      ),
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
    final shipmentData = context.select<ShipmentDetailCubit, ShipmentData?>((cubit) => cubit.state.data);
    if (shipmentData == null) {
      final loading = context.select<ShipmentDetailCubit, bool>((cubit) => cubit.state.loading);
      return Visibility(visible: loading, child: const LoadingIndicator());
    }

    return SingleChildScrollView(
      child: SafeArea(
        minimum: const EdgeInsets.all(Spacing.medium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: Spacing.normal,
          children: [
            Text('Main Data', style: textTheme.titleLarge),
            InfoTable(
              children: [
                InfoTableRow(label: const Text('ID'), child: Text(shipmentData.id.toString())),
                InfoTableRow(label: const Text('Shipment Type'), child: Text(shipmentData.shipmentType.name.defaultValue)),
                InfoTableRow(label: const Text('Transport Company'), child: Text(shipmentData.company?.name ?? '-')),
                InfoTableRow(
                  label: const Text('Date and Time'),
                  child: Text(shipmentData.datetime.toLocalString(AppConstants.localDateTimeFormat)),
                ),
                InfoTableRow(
                  label: const Text('Completed'),
                  child: CircleAvatar(
                    radius: 12,
                    backgroundColor: shipmentData.completed ? statusColor.success : statusColor.inProgress,
                    foregroundColor: Colors.white,
                    child: SvgIcon(shipmentData.completed ? SvgIcons.check : SvgIcons.close, size: 16),
                  ),
                ),
              ],
            ),
            Text('Vehicle Information', style: textTheme.titleLarge),
            InfoTable(
              children: [
                InfoTableRow(label: const Text('ID'), child: Text(shipmentData.id.toString())),
                InfoTableRow(
                    label: const Text('Shipment Type'), child: Text(shipmentData.shipmentType.name.defaultValue)),
                InfoTableRow(label: const Text('Transport Company'), child: Text(shipmentData.company?.name ?? '-')),
                InfoTableRow(
                  label: const Text('Date and Time'),
                  child: Text(shipmentData.datetime.toLocalString(AppConstants.localDateTimeFormat)),
                ),
                InfoTableRow(
                  label: const Text('Completed'),
                  child: CircleAvatar(
                    radius: 12,
                    backgroundColor: shipmentData.completed ? statusColor.success : statusColor.inProgress,
                    foregroundColor: Colors.white,
                    child: SvgIcon(shipmentData.completed ? SvgIcons.check : SvgIcons.close, size: 16),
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
