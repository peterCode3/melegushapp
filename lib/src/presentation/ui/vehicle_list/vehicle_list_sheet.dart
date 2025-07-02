import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/logic/user_profile.dart';
import 'package:melegush/src/utils/extensions/build_context_extensions.dart';

class VehicleListSheet extends StatelessWidget {
  const VehicleListSheet({super.key, required this.vehicles});

  final List<LogisticVehicleData> vehicles;

  @override
  Widget build(BuildContext context) {
    final localizations = context.localizations;
    final padding = const EdgeInsets.all(Spacing.normal) + EdgeInsets.only(bottom: context.mediaQueryPadding.bottom);

    Widget content;
    if (vehicles.isEmpty) {
      content = EmptyDataView(title: localizations.emptyVehiclesListMessage);
    } else {
      content = ListView.separated(
        padding: padding,
        itemCount: vehicles.length,
        separatorBuilder: (context, index) => const Gap(Spacing.small),
        itemBuilder: (context, index) {
          final vehicle = vehicles[index];
          return VehicleTile(
            onPressed: () {
              final isCustomer = context.read<UserProfileBloc>().state.data?.isCustomer ?? true;
              if (isCustomer) {
                context.push('/customer/logistic/vehicle/view/${vehicle.id}', extra: {'vehicle': vehicle});
              } else {
                context.push('/logistic/vehicle/view/${vehicle.id}', extra: {'vehicleData': vehicle});
              }
            },
            vehicleData: vehicle,
          );
        },
      );
    }

    return BottomSheetLayout(
      header: BottomSheetHeader(title: Text(localizations.vehiclesSheetTitle)),
      content: content,
    );
  }
}
