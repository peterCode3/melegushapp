import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:ui_components/ui_components.dart';

import 'logic/shipment_company_detail_cubit.dart';

class ViewShipmentCompanyScreen extends StatelessWidget {
  const ViewShipmentCompanyScreen({super.key, required this.id, this.shipmentCompanyData});

  final int id;
  final ShipmentCompanyData? shipmentCompanyData;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return ShipmentCompanyDetailCubit(
          id: id,
          shipmentCompanyData: shipmentCompanyData,
          shipmentRepository: RepositoryProvider.of(context),
        )..fetch();
      },
      child: const _ShipmentCompanyInfoView(),
    );
  }
}

class _ShipmentCompanyInfoView extends StatelessWidget {
  const _ShipmentCompanyInfoView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppToolbar(
        title: const Text('Shipment Company Info'),
        actions: [
          BlocSelector<ShipmentCompanyDetailCubit, ShipmentCompanyDetailState, ShipmentCompanyData?>(
            selector: (state) => state.data,
            builder: (context, data) {
              return Visibility(
                visible: data != null,
                child: IconButton(
                  onPressed: () {
                    context.push('/shipment/shipment-company/edit/${data!.id}', extra: {'shipmentCompanyData': data});
                  },
                  icon: const SvgIcon(SvgIcons.edit),
                ),
              );
            },
          ),
        ],
      ),
      body: const _ShipmentCompanyInfoContentView(),
    );
  }
}

class _ShipmentCompanyInfoContentView extends StatelessWidget {
  const _ShipmentCompanyInfoContentView();

  @override
  Widget build(BuildContext context) {
    final shipmentCompanyData = context.select<ShipmentCompanyDetailCubit, ShipmentCompanyData?>(
      (cubit) => cubit.state.data,
    );
    if (shipmentCompanyData == null) {
      final loading = context.select<ShipmentCompanyDetailCubit, bool>((cubit) => cubit.state.loading);
      return Visibility(visible: loading, child: const LoadingIndicator());
    }

    return SingleChildScrollView(
      child: SafeArea(
        minimum: const EdgeInsets.all(Spacing.medium),
        child: InfoTable(
          children: [
            InfoTableRow(label: const Text('ID'), child: Text(shipmentCompanyData.id.toString())),
            InfoTableRow(label: const Text('Name'), child: Text(shipmentCompanyData.name)),
            InfoTableRow(
              label: const Text('Icon'),
              child: Builder(
                builder: (context) {
                  final fileUrl = shipmentCompanyData.icon?.file;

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
