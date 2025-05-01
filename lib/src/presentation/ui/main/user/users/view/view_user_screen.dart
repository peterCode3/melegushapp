import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/helpers/user_permission_helper.dart';
import 'package:melegush/src/presentation/logic/user_profile.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

import 'logic/user_detail_cubit.dart';

class ViewUserScreen extends StatelessWidget {
  const ViewUserScreen({super.key, required this.id, this.userData});

  final int id;
  final UserData? userData;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return UserDetailCubit(id: id, userData: userData, userRepository: RepositoryProvider.of(context))..fetch();
      },
      child: const _UserInfoView(),
    );
  }
}

class _UserInfoView extends StatelessWidget {
  const _UserInfoView();

  @override
  Widget build(BuildContext context) {
    final hasPermission = context.select<UserProfileBloc, UserPermissionChecker>((bloc) => bloc.permissionChecker);

    return Scaffold(
      appBar: AppToolbar(
        title: Text(context.localizations.userInfoScreenTitle),
        actions: [
          if (hasPermission(UserPermissionConstants.editUsers))
            BlocSelector<UserDetailCubit, UserDetailState, UserData?>(
              selector: (state) => state.data,
              builder: (context, userData) {
                return Visibility(
                  visible: userData != null,
                  child: IconButton(
                    onPressed: () {
                      context.push('/user/user/edit/${userData!.id}', extra: {'user': userData});
                    },
                    icon: const SvgIcon(SvgIcons.edit),
                  ),
                );
              },
            ),
        ],
      ),
      body: const _UserInfoContentView(),
    );
  }
}

class _UserInfoContentView extends StatelessWidget {
  const _UserInfoContentView();

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme, :extension) = context.theme;
    final statusColor = extension<StatusColor>()!;
    final localizations = context.localizations;

    final userData = context.select<UserDetailCubit, UserData?>((cubit) => cubit.state.data);
    if (userData == null) {
      final loading = context.select<UserDetailCubit, bool>((cubit) => cubit.state.loading);
      return Visibility(visible: loading, child: const LoadingIndicator());
    }

    return SingleChildScrollView(
      child: SafeArea(
        minimum: const EdgeInsets.all(Spacing.medium),
        child: InfoTable(
          children: [
            InfoTableRow(label: Text(localizations.idColumnLabel), child: Text(userData.id.toString())),
            InfoTableRow(label: Text(localizations.firstNameColumnLabel), child: Text(userData.firstName)),
            InfoTableRow(label: Text(localizations.lastNameColumnLabel), child: Text(userData.lastName)),
            InfoTableRow(label: Text(localizations.usernameColumnLabel), child: Text(userData.username)),
            InfoTableRow(label: Text(localizations.emailColumnLabel), child: Text(userData.email)),
            InfoTableRow(label: Text(localizations.phoneNumberColumnLabel), child: Text(userData.phone)),
            InfoTableRow(
              label: Text(localizations.groupsColumnLabel),
              child: Text(userData.groups.isEmpty ? '-' : userData.groups.map((e) => e.title).join(', ')),
            ),
            InfoTableRow(
              label: Text(localizations.statusColumnLabel),
              child: Text(
                userData.isActive ? localizations.activeStatusLabel : localizations.notActiveStatusLabel,
                style: TextStyle(
                  color: userData.isActive ? statusColor.success : statusColor.pending,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            InfoTableRow(
              label: Text(localizations.staffMemberLabel),
              child: CircleAvatar(
                backgroundColor: userData.isStaff ? statusColor.success : colorScheme.error,
                foregroundColor: userData.isStaff ? Colors.white : colorScheme.onError,
                maxRadius: 12,
                child: SvgIcon(userData.isStaff ? SvgIcons.check : SvgIcons.close, size: 16),
              ),
            ),
            InfoTableRow(
              label: Text(localizations.superuserLabel),
              child: CircleAvatar(
                backgroundColor: userData.isSuperuser ? statusColor.success : colorScheme.error,
                foregroundColor: userData.isSuperuser ? Colors.white : colorScheme.onError,
                maxRadius: 12,
                child: SvgIcon(userData.isSuperuser ? SvgIcons.check : SvgIcons.close, size: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
