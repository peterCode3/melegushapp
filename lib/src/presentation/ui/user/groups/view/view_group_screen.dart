import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/helpers/user_permission_helper.dart';
import 'package:melegush/src/presentation/logic/user_profile.dart';
import 'package:melegush/src/presentation/resources/assets.dart';
import 'package:ui_components/ui_components.dart';

import 'logic/group_detail_cubit.dart';

class ViewGroupScreen extends StatelessWidget {
  const ViewGroupScreen({super.key, required this.id, this.groupData});

  final int id;
  final GroupData? groupData;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return GroupDetailCubit(id: id, groupData: groupData, userRepository: RepositoryProvider.of(context))..fetch();
      },
      child: const _GroupInfoView(),
    );
  }
}

class _GroupInfoView extends StatelessWidget {
  const _GroupInfoView();

  @override
  Widget build(BuildContext context) {
    final hasPermission = context.select<UserProfileBloc, UserPermissionChecker>((bloc) => bloc.permissionChecker);

    return Scaffold(
      appBar: AppToolbar(
        title: Text(context.localizations.groupInfoScreenTitle),
        actions: [
          if (hasPermission(UserPermissionConstants.editGroups))
            BlocSelector<GroupDetailCubit, GroupDetailState, GroupData?>(
              selector: (state) => state.data,
              builder: (context, groupData) {
                return Visibility(
                  visible: groupData != null,
                  child: IconButton(
                    onPressed: () {
                      context.push('/user/group/edit/${groupData!.id}', extra: {'group': groupData});
                    },
                    icon: const SvgIcon(SvgIcons.edit),
                  ),
                );
              },
            ),
        ],
      ),
      body: const _GroupInfoContentView(),
    );
  }
}

class _GroupInfoContentView extends StatelessWidget {
  const _GroupInfoContentView();

  @override
  Widget build(BuildContext context) {
    final groupData = context.select<GroupDetailCubit, GroupData?>((cubit) => cubit.state.data);
    if (groupData == null) {
      final loading = context.select<GroupDetailCubit, bool>((cubit) => cubit.state.loading);
      return Visibility(visible: loading, child: const LoadingIndicator());
    }

    final localizations = context.localizations;

    return SingleChildScrollView(
      child: SafeArea(
        minimum: const EdgeInsets.all(Spacing.medium),
        child: InfoTable(
          children: [
            InfoTableRow(label: Text(localizations.idColumnLabel), child: Text(groupData.id.toString())),
            InfoTableRow(label: Text(localizations.titleColumnLabel), child: Text(groupData.title)),
            InfoTableRow(label: Text(localizations.nameColumnLabel), child: Text(groupData.name)),
          ],
        ),
      ),
    );
  }
}
