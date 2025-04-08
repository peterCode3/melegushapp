import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/components/svg_icon.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/utils.dart';

import '../../../../../data/model/shipment/vehicle_task_type_model.dart';
import 'logic/vehicle_task_type_detail_cubit.dart';

class ViewVehicleTaskTypeScreen extends StatelessWidget {
  const ViewVehicleTaskTypeScreen({super.key, required this.id, this.vehicleTaskTypeData});

  final int id;
  final VehicleTaskTypeData? vehicleTaskTypeData;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return VehicleTaskTypeDetailCubit(
          id: id,
          vehicleTaskTypeData: vehicleTaskTypeData,
          shipmentRepository: RepositoryProvider.of(context),
        )..fetch();
      },
      child: const _VehicleTaskTypeInfoView(),
    );
  }
}

class _VehicleTaskTypeInfoView extends StatelessWidget {
  const _VehicleTaskTypeInfoView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppToolbar(
        title: const Text('VehicleTask Type Info'),
        actions: [
          IconButton(
            onPressed: () {
              final VehicleTaskTypeId = context.read<VehicleTaskTypeDetailCubit>().id;
              context.push('/VehicleTaskType/VehicleTaskType/edit/$VehicleTaskTypeId');
            },
            icon: const SvgIcon(SvgIcons.edit),
          ),
        ],
      ),
      body: const _VehicleTaskTypeInfoContentView(),
    );
  }
}

class _VehicleTaskTypeInfoContentView extends StatelessWidget {
  const _VehicleTaskTypeInfoContentView();

  @override
  Widget build(BuildContext context) {
    final languageCode = context.locale.languageCode;
    final vehicleTaskTypeData = context.select<VehicleTaskTypeDetailCubit, VehicleTaskTypeData?>(
      (cubit) => cubit.state.data,
    );
    if (vehicleTaskTypeData == null) {
      final loading = context.select<VehicleTaskTypeDetailCubit, bool>((cubit) => cubit.state.loading);
      return Visibility(visible: loading, child: const LoadingIndicator());
    }

    return SingleChildScrollView(
      child: SafeArea(
        minimum: const EdgeInsets.all(Spacing.medium),
        child: InfoTable(
          children: [
            InfoTableRow(label: const Text('Id'), child: Text(vehicleTaskTypeData.id.toString())),
            InfoTableRow(label: const Text('Name'), child: Text(vehicleTaskTypeData.name?.defaultValue ?? '')),
            InfoTableRow(
              label: const Text('Icon'),
              child: Builder(
                builder: (context) {
                  final fileUrl = vehicleTaskTypeData.icon?.file;

                  if (fileUrl == null) {
                    return const Text('-');
                  }

                  if (fileUrl.toString().endsWith('svg')) {
                    return SvgPicture.network(fileUrl.toString(), fit: BoxFit.cover, height: 32);
                  }

                  return NetworkImageBuilder(
                    imageUrl: fileUrl.toString(),
                    fit: BoxFit.cover,
                    height: 32,
                    placeholderBuilder: (context) => const CommonShimmer(child: Material()),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
