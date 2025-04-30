import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/data/model/logistic/delivery_status_model.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/logic/user_profile.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

import 'logic/delivery_status_detail_cubit.dart';

class ViewDeliveryStatusScreen extends StatelessWidget {
  const ViewDeliveryStatusScreen({super.key, required this.id, this.deliveryStatusData});

  final int id;
  final LogisticDeliveryStatusData? deliveryStatusData;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return DeliveryStatusDetailCubit(
          id: id,
          deliveryStatusData: deliveryStatusData,
          logisticRepository: RepositoryProvider.of(context),
        )..fetch();
      },
      child: const _DeliveryStatusInfoView(),
    );
  }
}

class _DeliveryStatusInfoView extends StatelessWidget {
  const _DeliveryStatusInfoView();

  @override
  Widget build(BuildContext context) {
    final localizations = context.localizations;

    final userPermissions = context.select<UserProfileBloc, List<String>>((bloc) => bloc.state.data?.permissions ?? []);
    final isSuperUser = context.select<UserProfileBloc, bool>((bloc) => bloc.state.data?.isSuperuser ?? false);

    bool hasPermission(String permissionName) {
      if (isSuperUser) return true;
      final permissionRegex = RegExp(permissionName, caseSensitive: false);
      return userPermissions.any(permissionRegex.hasMatch);
    }

    return Scaffold(
      appBar: AppToolbar(
        title: Text(localizations.deliveryStatusInfoScreenTitle),
        actions: [
          if (hasPermission('logistic.change_deliverystatus'))
            BlocSelector<DeliveryStatusDetailCubit, DeliveryStatusDetailState, LogisticDeliveryStatusData?>(
              selector: (state) => state.data,
              builder: (context, data) {
                return Visibility(
                  visible: data != null,
                  child: IconButton(
                    onPressed: () {
                      context.push('/logistic/delivery-status/edit/${data!.id}', extra: {'deliveryStatus': data});
                    },
                    icon: const SvgIcon(SvgIcons.edit),
                  ),
                );
              },
            ),
        ],
      ),
      body: const _DeliveryStatusInfoContentView(),
    );
  }
}

class _DeliveryStatusInfoContentView extends StatelessWidget {
  const _DeliveryStatusInfoContentView();

  @override
  Widget build(BuildContext context) {
    final languageCode = context.locale.languageCode;
    final localizations = context.localizations;

    final deliveryStatusData = context.select<DeliveryStatusDetailCubit, LogisticDeliveryStatusData?>(
      (cubit) => cubit.state.data,
    );
    if (deliveryStatusData == null) {
      final loading = context.select<DeliveryStatusDetailCubit, bool>((cubit) => cubit.state.loading);
      return Visibility(visible: loading, child: const LoadingIndicator());
    }

    return SingleChildScrollView(
      child: SafeArea(
        minimum: const EdgeInsets.all(Spacing.medium),
        child: InfoTable(
          children: [
            InfoTableRow(label: Text(localizations.idColumnLabel), child: Text(deliveryStatusData.id.toString())),
            InfoTableRow(
              label: Text(localizations.nameColumnLabel),
              child: Text(deliveryStatusData.name.byLocale(languageCode)),
            ),
            InfoTableRow(
              label: Text(localizations.iconColumnLabel),
              child: Builder(
                builder: (context) {
                  final fileUrl = deliveryStatusData.icon?.file;

                  if (fileUrl == null) {
                    return const Text('-');
                  }

                  if (fileUrl.endsWith('svg')) {
                    return SvgPicture.network(fileUrl, fit: BoxFit.cover, height: 32);
                  }

                  return NetworkImageBuilder(
                    imageUrl: fileUrl,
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
