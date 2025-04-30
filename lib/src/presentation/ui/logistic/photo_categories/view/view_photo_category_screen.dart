import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/data/model/logistic/photo_category_model.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/logic/user_profile.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

import 'logic/photo_category_detail_cubit.dart';

class ViewPhotoCategoryScreen extends StatelessWidget {
  const ViewPhotoCategoryScreen({super.key, required this.id, this.photoCategoryData});

  final int id;
  final LogisticPhotoCategoryData? photoCategoryData;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return PhotoCategoryCubit(
          id: id,
          photoCategoryData: photoCategoryData,
          logisticRepository: RepositoryProvider.of(context),
        )..fetch();
      },
      child: const _PhotoCategoryInfoView(),
    );
  }
}

class _PhotoCategoryInfoView extends StatelessWidget {
  const _PhotoCategoryInfoView();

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
        title: Text(localizations.photoCategoryInfoScreenTitle),
        actions: [
          if (hasPermission('logistic.change_vehiclephotocategory'))
            BlocSelector<PhotoCategoryCubit, PhotoCategoryState, LogisticPhotoCategoryData?>(
              selector: (state) => state.data,
              builder: (context, data) {
                return Visibility(
                  visible: data != null,
                  child: IconButton(
                    onPressed: () {
                      context.push('/logistic/vehicle-photo-category/edit/$data!.id', extra: {'photoCategory': data});
                    },
                    icon: const SvgIcon(SvgIcons.edit),
                  ),
                );
              },
            ),
        ],
      ),
      body: const _PhotoCategoryInfoContentView(),
    );
  }
}

class _PhotoCategoryInfoContentView extends StatelessWidget {
  const _PhotoCategoryInfoContentView();

  @override
  Widget build(BuildContext context) {
    final languageCode = context.locale.languageCode;
    final localizations = context.localizations;

    final photoCategoryData = context.select<PhotoCategoryCubit, LogisticPhotoCategoryData?>(
      (cubit) => cubit.state.data,
    );
    if (photoCategoryData == null) {
      final loading = context.select<PhotoCategoryCubit, bool>((cubit) => cubit.state.loading);
      return Visibility(visible: loading, child: const LoadingIndicator());
    }

    return SingleChildScrollView(
      child: SafeArea(
        minimum: const EdgeInsets.all(Spacing.medium),
        child: InfoTable(
          children: [
            InfoTableRow(label: Text(localizations.idColumnLabel), child: Text(photoCategoryData.id.toString())),
            InfoTableRow(
              label: Text(localizations.nameColumnLabel),
              child: Text(photoCategoryData.name.byLocale(languageCode)),
            ),
          ],
        ),
      ),
    );
  }
}
