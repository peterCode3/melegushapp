import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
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
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final vehicleData = context.select<VehicleDetailCubit, LogisticVehicleData?>((cubit) => cubit.state.data);
    if (vehicleData == null) {
      final loading = context.select<VehicleDetailCubit, bool>((cubit) => cubit.state.loading);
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
                InfoTableRow(label: const Text('Id'), child: Text(vehicleData.id.toString())),
                InfoTableRow(label: const Text('Manufacture'), child: Text(vehicleData.manufacturer)),
                InfoTableRow(label: const Text('Model'), child: Text(vehicleData.model)),
                InfoTableRow(label: const Text('VIN'), child: Text(vehicleData.vin)),
                InfoTableRow(label: const Text('Customer'), child: Text(vehicleData.customer?.fullName ?? ' ')),
                InfoTableRow(
                  label: const Text('Delivery Destinations'),
                  child: Text(
                    '${vehicleData.destination?.country.byLocale(languageCode)}, ${vehicleData.destination?.city.byLocale(languageCode)}',
                  ),
                ),
                InfoTableRow(
                  label: const Text('Status'),
                  child: Text(vehicleData.status?.status?.name.byLocale(languageCode) ?? ' '),
                ),
                InfoTableRow(label: const Text('Container Number'), child: Text(vehicleData.containerNo ?? '')),
                InfoTableRow(label: const Text('Keys'), child: Text(vehicleData.isKey ? 'Yes' : 'No')),
                InfoTableRow(label: const Text('Hybrid'), child: Text(vehicleData.isHybrid ? 'Yes' : 'No')),
              ],
            ),
            Text('Vehicle Characteristics', style: textTheme.titleLarge),
            InfoTable(
              children: [
                InfoTableRow(
                  label: const Text('Years of Manufacture'),
                  child: Text(vehicleData.characteristics?.year ?? ''),
                ),
                InfoTableRow(label: const Text('Color'), child: Text(vehicleData.characteristics?.color ?? '')),
                InfoTableRow(label: const Text('Lot ID'), child: Text(vehicleData.characteristics?.lotId ?? '')),
                InfoTableRow(label: const Text('Buyer ID'), child: Text(vehicleData.characteristics?.buyerId ?? ' ')),
              ],
            ),
            Text('Vehicle Title Information', style: textTheme.titleLarge),
            InfoTable(
              children: [
                InfoTableRow(
                  label: const Text('Title'),
                  child: Text((vehicleData.title?.isTitle ?? false) ? 'Yes' : 'No'),
                ),
                InfoTableRow(
                  label: const Text('Title Type'),
                  child: Text(vehicleData.title?.titleType?.toUpperCase() ?? ''),
                ),
                InfoTableRow(
                  label: const Text('Title Received Date'),
                  child: Text(vehicleData.title?.titleReceivedDate?.toLocalString(AppConstants.localDateFormat) ?? ''),
                ),
                InfoTableRow(label: const Text('Title Number'), child: Text(vehicleData.title?.titleNo ?? ' ')),
                InfoTableRow(label: const Text('Title State'), child: Text(vehicleData.title?.titleState ?? ' ')),
                InfoTableRow(label: const Text('Title Amount'), child: Text(vehicleData.title?.titleAmount ?? ' ')),
              ],
            ),
            if (vehicleData.photos.isNotEmpty) ...[
              Text('Photos', style: textTheme.titleLarge),
              Text(vehicleData.photos.first.category.name.byLocale(languageCode), style: textTheme.bodyLarge),
              GridView.builder(
                itemCount: vehicleData.photos.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  childAspectRatio: 1,
                  mainAxisSpacing: Spacing.normal,
                  crossAxisSpacing: Spacing.normal,
                  crossAxisCount: 3,
                ),
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                itemBuilder: (context, index) {
                  final data = vehicleData.photos[index].file;
                  return NetworkImageBuilder(
                    imageUrl: data.file,
                    borderRadius: ShapeBorderRadius.normal,
                    placeholderBuilder: (context) => const CommonShimmer(child: Material()),
                  );
                },
              ),
            ],
            Text('Delivery History', style: textTheme.titleLarge),
            Card(
              child: ListView.separated(
                itemCount: vehicleData.history.length,
                shrinkWrap: true,
                padding: const EdgeInsets.all(Spacing.normal),
                physics: const NeverScrollableScrollPhysics(),
                itemBuilder: (context, index) {
                  final data = vehicleData.history[index];
                  return Row(
                    children: [
                      const Text('-'),
                      const Gap(Spacing.medium),
                      Text(data.datetime?.toLocalString(AppConstants.localDateFormat) ?? ''),
                      const Gap(Spacing.small),
                      Text(data.status?.name.defaultValue ?? ''),
                    ],
                  );
                },
                separatorBuilder: (context, index) {
                  return const Gap(Spacing.medium);
                },
              ),
            ),
            const Gap(Spacing.medium),
          ],
        ),
      ),
    );
  }
}
