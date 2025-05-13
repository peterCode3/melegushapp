import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/data/model/shipment/shipment_model.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/helpers/user_permission_helper.dart';
import 'package:melegush/src/presentation/logic/shipment_detail.dart';
import 'package:melegush/src/presentation/logic/user_profile.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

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

    final hasPermission = context.select<UserProfileBloc, UserPermissionChecker>((bloc) => bloc.permissionChecker);

    return Scaffold(
      appBar: AppToolbar(
        title: Text(localizations.shipmentInfoScreenTitle),
        actions: [
          if (hasPermission(UserPermissionConstants.editShipment))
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
    final localizations = context.localizations;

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
            Text(localizations.mainDataTitle, style: textTheme.titleLarge),
            InfoTable(
              children: [
                InfoTableRow(label: Text(localizations.idColumnLabel), child: Text(shipmentData.id.toString())),
                InfoTableRow(
                  label: Text(localizations.shipmentTypeColumnLabel),
                  child: Text(shipmentData.shipmentType.name.defaultValue),
                ),
                InfoTableRow(
                  label: Text(localizations.transportCompanyColumnLabel),
                  child: Text(shipmentData.company?.name ?? '-'),
                ),
                InfoTableRow(
                  label: Text(localizations.dateAndTimeColumnLabel),
                  child: Text(shipmentData.datetime.toLocalString(AppConstants.localDateTimeFormat)),
                ),
                InfoTableRow(
                  label: Text(localizations.completedColumnLabel),
                  child: CircleAvatar(
                    radius: 12,
                    backgroundColor: shipmentData.completed ? statusColor.success : statusColor.inProgress,
                    foregroundColor: Colors.white,
                    child: SvgIcon(shipmentData.completed ? SvgIcons.check : SvgIcons.close, size: 16),
                  ),
                ),
              ],
            ),
            if (shipmentData.vehicles.isNotEmpty) ...[
              Text(localizations.vehicleInformationTitle, style: textTheme.titleLarge),
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                itemCount: shipmentData.vehicles.length,
                separatorBuilder: (context, index) => const Gap(Spacing.small),
                itemBuilder: (context, index) {
                  final vehicleData = shipmentData.vehicles[index].vehicle;
                  return VehicleTile(
                    vehicleData: vehicleData,
                    onPressed: () {
                      context.push('/logistic/vehicle/view/${vehicleData.id}', extra: {'vehicleData': vehicleData});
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
