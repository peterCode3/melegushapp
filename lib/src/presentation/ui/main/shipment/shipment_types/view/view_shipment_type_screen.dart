import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/helpers/user_permission_helper.dart';
import 'package:melegush/src/presentation/logic/user_profile.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:ui_components/ui_components.dart';

import 'logic/shipment_type_detail_cubit.dart';

class ViewShipmentTypeScreen extends StatelessWidget {
  const ViewShipmentTypeScreen({super.key, required this.id, this.shipmentTypeData});

  final int id;
  final ShipmentTypeData? shipmentTypeData;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return ShipmentTypeDetailCubit(
          id: id,
          shipmentTypeData: shipmentTypeData,
          shipmentRepository: RepositoryProvider.of(context),
        )..fetch();
      },
      child: const _ShipmentTypeInfoView(),
    );
  }
}

class _ShipmentTypeInfoView extends StatelessWidget {
  const _ShipmentTypeInfoView();

  @override
  Widget build(BuildContext context) {
    final localizations = context.localizations;

    final hasPermission = context.select<UserProfileBloc, UserPermissionChecker>((bloc) => bloc.permissionChecker);

    return Scaffold(
      appBar: AppToolbar(
        title: Text(localizations.shipmentTypeInfoScreenTitle),
        actions: [
          if (hasPermission(UserPermissionConstants.editShipmentType))
            BlocSelector<ShipmentTypeDetailCubit, ShipmentTypeDetailState, ShipmentTypeData?>(
              selector: (state) => state.data,
              builder: (context, data) {
                return Visibility(
                  visible: data != null,
                  child: IconButton(
                    onPressed: () {
                      context.push('/shipment/shipment-type/edit/${data!.id}', extra: {'shipmentTypeData': data});
                    },
                    icon: const SvgIcon(SvgIcons.edit),
                  ),
                );
              },
            ),
        ],
      ),
      body: const _ShipmentTypeInfoContentView(),
    );
  }
}

class _ShipmentTypeInfoContentView extends StatelessWidget {
  const _ShipmentTypeInfoContentView();

  @override
  Widget build(BuildContext context) {
    final shipmentTypeData = context.select<ShipmentTypeDetailCubit, ShipmentTypeData?>((cubit) => cubit.state.data);
    if (shipmentTypeData == null) {
      final loading = context.select<ShipmentTypeDetailCubit, bool>((cubit) => cubit.state.loading);
      return Visibility(visible: loading, child: const LoadingIndicator());
    }

    final localizations = context.localizations;

    return SingleChildScrollView(
      child: SafeArea(
        minimum: const EdgeInsets.all(Spacing.medium),
        child: InfoTable(
          children: [
            InfoTableRow(label: Text(localizations.idColumnLabel), child: Text(shipmentTypeData.id.toString())),
            InfoTableRow(label: Text(localizations.nameColumnLabel), child: Text(shipmentTypeData.name.defaultValue)),
            InfoTableRow(
              label: Text(localizations.iconColumnLabel),
              child: Builder(
                builder: (context) {
                  final fileUrl = shipmentTypeData.icon?.file;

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
