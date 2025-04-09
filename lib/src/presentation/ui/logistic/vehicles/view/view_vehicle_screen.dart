import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

import 'logic/vehicle_detail_cubit.dart';

class ViewVehicleScreen extends StatelessWidget {
  const ViewVehicleScreen({super.key, required this.id, this.vehicleData});

  final int id;
  final LogisticVehicleData? vehicleData;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return VehicleDetailCubit(id: id, vehicleData: vehicleData, logisticRepository: RepositoryProvider.of(context))
          ..fetch();
      },
      child: const _VehicleInfoView(),
    );
  }
}

class _VehicleInfoView extends StatelessWidget {
  const _VehicleInfoView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppToolbar(
        title: const Text('Vehicle Info'),
        actions: [
          BlocSelector<VehicleDetailCubit, VehicleDetailState, LogisticVehicleData?>(
            selector: (state) => state.data,
            builder: (context, data) {
              return Visibility(
                visible: data != null,
                child: IconButton(
                  onPressed: () {
                    context.push('/logistic/vehicle/edit/${data!.id}', extra: {'vehicleData': data});
                  },
                  icon: const SvgIcon(SvgIcons.edit),
                ),
              );
            },
          ),
        ],
      ),
      body: const _VehicleInfoContentView(),
    );
  }
}

class _VehicleInfoContentView extends StatelessWidget {
  const _VehicleInfoContentView();

  @override
  Widget build(BuildContext context) {
    final languageCode = context.locale.languageCode;
    final vehicleData = context.select<VehicleDetailCubit, LogisticVehicleData?>((cubit) => cubit.state.data);
    if (vehicleData == null) {
      final loading = context.select<VehicleDetailCubit, bool>((cubit) => cubit.state.loading);
      return Visibility(visible: loading, child: const LoadingIndicator());
    }

    return SingleChildScrollView(
      child: SafeArea(
        minimum: const EdgeInsets.all(Spacing.medium),
        child: InfoTable(
          children: [
            InfoTableRow(label: const Text('ID'), child: Text(vehicleData.id.toString())),
            InfoTableRow(
              label: const Text('Vehicle Make'),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(vehicleData.manufacturer),
                  if (vehicleData.characteristics?.color != null)
                    Text('${vehicleData.characteristics?.color}, ${vehicleData.characteristics?.year}'),
                ],
              ),
            ),
            InfoTableRow(label: const Text('VIN'), child: Text(vehicleData.vin)),
            InfoTableRow(
              label: const Text('Delivery Destinations'),
              child: Text(
                '${vehicleData.destination?.country.byLocale(languageCode)}, ${vehicleData.destination?.city.byLocale(languageCode)}',
              ),
            ),
            InfoTableRow(label: const Text('Customer'), child: Text(vehicleData.customer?.fullName ?? ' ')),
            InfoTableRow(
              label: const Text('Status'),
              child: Text(vehicleData.status?.status?.name.byLocale(languageCode) ?? ' '),
            ),
          ],
        ),
      ),
    );
  }
}
