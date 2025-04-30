import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/data/model/logistic/destination_model.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/logic/user_profile.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

import 'logic/destination_detail_cubit.dart';

class ViewDestinationScreen extends StatelessWidget {
  const ViewDestinationScreen({super.key, required this.id, this.destinationData});

  final int id;
  final LogisticDestinationData? destinationData;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return DestinationDetailCubit(
          id: id,
          destinationData: destinationData,
          logisticRepository: RepositoryProvider.of(context),
        )..fetch();
      },
      child: const _DestinationInfoView(),
    );
  }
}

class _DestinationInfoView extends StatelessWidget {
  const _DestinationInfoView();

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
        title: Text(localizations.destinationInfoScreenTitle),
        actions: [
          if (hasPermission('logistic.change_deliverydestination'))
            BlocSelector<DestinationDetailCubit, DestinationDetailState, LogisticDestinationData?>(
              selector: (state) => state.data,
              builder: (context, data) {
                return Visibility(
                  visible: data != null,
                  child: IconButton(
                    onPressed: () {
                      context.push(
                        '/logistic/destination/edit/${context.read<DestinationDetailCubit>().id}',
                        extra: {'destination': data},
                      );
                    },
                    icon: const SvgIcon(SvgIcons.edit),
                  ),
                );
              },
            ),
        ],
      ),
      body: const _DestinationInfoContentView(),
    );
  }
}

class _DestinationInfoContentView extends StatelessWidget {
  const _DestinationInfoContentView();

  @override
  Widget build(BuildContext context) {
    final languageCode = context.locale.languageCode;
    final localizations = context.localizations;

    final destinationData = context.select<DestinationDetailCubit, LogisticDestinationData?>(
      (cubit) => cubit.state.data,
    );
    if (destinationData == null) {
      final loading = context.select<DestinationDetailCubit, bool>((cubit) => cubit.state.loading);
      return Visibility(visible: loading, child: const LoadingIndicator());
    }

    return SingleChildScrollView(
      child: SafeArea(
        minimum: const EdgeInsets.all(Spacing.medium),
        child: InfoTable(
          children: [
            InfoTableRow(label: Text(localizations.idColumnLabel), child: Text(destinationData.id.toString())),
            InfoTableRow(
              label: Text(localizations.countryColumnLabel),
              child: Text(destinationData.country.byLocale(languageCode)),
            ),
            InfoTableRow(
              label: Text(localizations.cityColumnLabel),
              child: Text(destinationData.city.byLocale(languageCode)),
            ),
            InfoTableRow(
              label: Text(localizations.iconColumnLabel),
              child: Builder(
                builder: (context) {
                  final fileUrl = destinationData.icon?.file;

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
