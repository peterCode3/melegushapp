import 'dart:io';

import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:cross_file/cross_file.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/core/base/progress_status.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/helpers/loading_dialog_handler.dart';
import 'package:melegush/src/presentation/helpers/permission_handler.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/presentation/ui/user/users/logic/users_bloc.dart';
import 'package:melegush/src/presentation/ui/user/users/logic/users_event.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

import '../widgets/groups_search_sheet.dart';
import 'logic/manage_user_cubit.dart';
import 'logic/manage_user_state.dart';

class ManageUserScreen extends StatelessWidget {
  const ManageUserScreen({super.key, this.id, this.userData});

  final int? id;
  final UserData? userData;

  Future<void> _onStatusChanged(BuildContext context, ManageUserState state) async {
    if (state.status case ProgressStatusSuccess<UserData>()) {
      if (state.isEdit) {
        showSuccessMessage(context: context, content: context.localizations.userUpdatedSuccessMessage);
      } else {
        showSuccessMessage(context: context, content: context.localizations.userCreatedSuccessMessage);
      }
      context.read<UsersBloc>().add(const UsersPageChanged(page: 1));
      context.navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return ManageUserCubit(
          userId: id,
          userData: userData,
          loadingHandler: LoadingDialogHandler(context: context),
          photosPermissionHandler: PhotosPermissionHandler(context),
          userRepository: RepositoryProvider.of(context),
        )..fetchFormData();
      },
      child: BlocListener<ManageUserCubit, ManageUserState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: _onStatusChanged,
        child: const _ManageUserView(),
      ),
    );
  }
}

class _ManageUserView extends StatelessWidget {
  const _ManageUserView();

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final bool isEdit = context.select<ManageUserCubit, bool>((cubit) => cubit.state.isEdit);
    final localizations = context.localizations;

    return Scaffold(
      appBar: AppToolbar(title: Text(isEdit ? localizations.editUserScreenTitle : localizations.newUserScreenTitle)),
      bottomNavigationBar: Material(
        color: colorScheme.surfaceContainer,
        child: BottomPersistenceBar(
          children: [
            BlocSelector<ManageUserCubit, ManageUserState, bool>(
              selector: (state) => !state.isPure && state.isValid,
              builder: (context, isValid) {
                return ElevatedButton(
                  style: ElevatedButtonPrimaryStyle(context),
                  onPressed: isValid ? () => context.read<ManageUserCubit>().save() : null,
                  child: Text(isEdit ? localizations.saveButtonLabel : localizations.createButtonLabel),
                );
              },
            ),
          ],
        ),
      ),
      body: const _ManageUserForm(),
    );
  }
}

class _ManageUserForm extends StatefulWidget {
  const _ManageUserForm();

  @override
  State<_ManageUserForm> createState() => _ManageUserFormState();
}

class _ManageUserFormState extends State<_ManageUserForm> {
  late final TextEditingController _firsNameController;
  late final TextEditingController _lastNameController;
  late final TextEditingController _usernameController;
  late final TextEditingController _emailAddressController;
  late final TextEditingController _phoneNumberController;
  late final TextEditingController _passwordController;

  @override
  void initState() {
    super.initState();
    final state = context.read<ManageUserCubit>().state;
    _firsNameController = TextEditingController(text: state.firstNameInput.value);
    _lastNameController = TextEditingController(text: state.lastNameInput.value);
    _usernameController = TextEditingController(text: state.usernameInput.value);
    _emailAddressController = TextEditingController(text: state.emailAddressInput.value);
    _phoneNumberController = TextEditingController(text: state.phoneNumberInput.value);
    _passwordController = TextEditingController(text: state.passwordInput.value);
  }

  @override
  void dispose() {
    _firsNameController.dispose();
    _lastNameController.dispose();
    _usernameController.dispose();
    _emailAddressController.dispose();
    _phoneNumberController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _selectGroups() async {
    final state = context.read<ManageUserCubit>().state;

    final result = await showCommonBottomSheet<List<GroupData>>(
      context: context,
      builder: (context) {
        return GroupsSearchSheet(groups: state.formData.data?.groups ?? [], selectedGroups: state.groups);
      },
    );
    if (result != null && mounted) {
      context.read<ManageUserCubit>().onGroupsSelected(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final localizations = context.localizations;

    return SingleChildScrollView(
      child: SafeArea(
        minimum: const EdgeInsets.all(Spacing.medium),
        child: CompatConstrainedBox(
          child: Column(
            spacing: Spacing.medium,
            children: [
              Builder(
                builder: (context) {
                  return _UserAvatarPicker(
                    avatar: context.select<ManageUserCubit, FileAttachment?>((cubit) => cubit.state.avatar.value),
                    file: context.select<ManageUserCubit, XFile?>((cubit) => cubit.state.avatarFile.value),
                    onSelectAvatar: () => context.read<ManageUserCubit>().chooseAvatar(),
                    onRemoveAvatar: () => context.read<ManageUserCubit>().removeAvatar(),
                  );
                },
              ),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(Spacing.normal),
                  child: Column(
                    spacing: Spacing.normal,
                    children: [
                      BlocSelector<ManageUserCubit, ManageUserState, UserFirstNameInput>(
                        selector: (state) => state.firstNameInput,
                        builder: (context, firstNameInput) {
                          return TextFormField(
                            controller: _firsNameController,
                            keyboardType: TextInputType.name,
                            textInputAction: TextInputAction.next,
                            onChanged: (value) => context.read<ManageUserCubit>().onFirstNameChanged(value),
                            decoration: InputDecoration(
                              hintText: localizations.firstNameFieldHint,
                              labelText: localizations.firstNameFieldLabel,
                              errorText: firstNameInput.displayError?.getErrorMessage(context),
                            ),
                          );
                        },
                      ),
                      BlocSelector<ManageUserCubit, ManageUserState, UserLastNameInput>(
                        selector: (state) => state.lastNameInput,
                        builder: (context, state) {
                          return TextFormField(
                            controller: _lastNameController,
                            keyboardType: TextInputType.name,
                            textInputAction: TextInputAction.next,
                            onChanged: (value) => context.read<ManageUserCubit>().onLastNameChanged(value),
                            decoration: InputDecoration(
                              hintText: localizations.lastNameFieldHint,
                              labelText: localizations.lastNameFieldLabel,
                            ),
                          );
                        },
                      ),
                      BlocSelector<ManageUserCubit, ManageUserState, UsernameInput>(
                        selector: (state) => state.usernameInput,
                        builder: (context, state) {
                          return TextFormField(
                            controller: _usernameController,
                            keyboardType: TextInputType.name,
                            textInputAction: TextInputAction.next,
                            autofillHints: {AutofillHints.newUsername},
                            onChanged: (value) => context.read<ManageUserCubit>().onUsernameChanged(value),
                            decoration: InputDecoration(
                              hintText: localizations.usernameFieldHint,
                              labelText: localizations.usernameFieldLabel,
                              errorText: state.displayError?.getErrorMessage(context),
                            ),
                          );
                        },
                      ),
                      BlocSelector<ManageUserCubit, ManageUserState, EmailAddressInput>(
                        selector: (state) => state.emailAddressInput,
                        builder: (context, state) {
                          return TextFormField(
                            controller: _emailAddressController,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            onChanged: (value) => context.read<ManageUserCubit>().onEmailAddressChanged(value),
                            decoration: InputDecoration(
                              hintText: localizations.emailAddressFieldHint,
                              labelText: localizations.emailAddressFieldLabel,
                              errorText: state.displayError?.getErrorMessage(context),
                            ),
                          );
                        },
                      ),
                      BlocSelector<ManageUserCubit, ManageUserState, PhoneNumberInput>(
                        selector: (state) => state.phoneNumberInput,
                        builder: (context, state) {
                          return TextFormField(
                            controller: _phoneNumberController,
                            keyboardType: TextInputType.phone,
                            textInputAction: TextInputAction.next,
                            onChanged: (value) => context.read<ManageUserCubit>().onPhoneNumberChanged(value),
                            decoration: InputDecoration(
                              hintText: localizations.phoneNumberFieldHint,
                              labelText: localizations.phoneNumberHintLabel,
                              errorText: state.displayError?.getErrorMessage(context),
                            ),
                          );
                        },
                      ),
                      BlocSelector<ManageUserCubit, ManageUserState, PasswordInput>(
                        selector: (state) => state.passwordInput,
                        builder: (context, state) {
                          return PasswordTextField(
                            controller: _passwordController,
                            onChanged: (value) => context.read<ManageUserCubit>().onPasswordChanged(value),
                            hintText: localizations.passwordFieldHint,
                            labelText: localizations.passwordFieldLabel,
                            errorText: state.displayError?.getErrorMessage(context),
                            textInputAction: TextInputAction.done,
                            autofillHints: {AutofillHints.newPassword},
                          );
                        },
                      ),
                      BlocSelector<ManageUserCubit, ManageUserState, List<GroupData>>(
                        selector: (state) => state.groups,
                        builder: (context, groups) {
                          return GestureDetector(
                            onTap: _selectGroups,
                            child: InputDecorator(
                              isEmpty: groups.isEmpty,
                              decoration: InputDecoration(
                                hintText: localizations.groupsFieldHint,
                                labelText: localizations.groupsFieldLabel,
                                floatingLabelBehavior: FloatingLabelBehavior.always,
                              ),
                              child: Wrap(
                                spacing: Spacing.small,
                                runSpacing: Spacing.small,
                                children: List.generate(groups.length, (index) {
                                  final group = groups.elementAt(index);
                                  return Chip(
                                    clipBehavior: Clip.antiAlias,
                                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                    label: Text(group.title),
                                    deleteIcon: const SvgIcon(SvgIcons.close),
                                    onDeleted: () => context.read<ManageUserCubit>().onGroupRemoved(group.id),
                                  );
                                }),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              Card(
                clipBehavior: Clip.antiAlias,
                child: ListTileTheme.merge(
                  contentPadding: const EdgeInsetsDirectional.only(start: Spacing.normal, end: Spacing.small),
                  controlAffinity: ListTileControlAffinity.trailing,
                  child: Column(
                    children: [
                      BlocSelector<ManageUserCubit, ManageUserState, bool>(
                        selector: (state) => state.isActive,
                        builder: (context, isActive) {
                          return SwitchListTile(
                            title: Text(localizations.activeStatusLabel),
                            value: isActive,
                            inactiveThumbColor: colorScheme.onSurfaceVariant,
                            onChanged: (value) => context.read<ManageUserCubit>().onIsActiveChanged(value),
                          );
                        },
                      ),
                      BlocSelector<ManageUserCubit, ManageUserState, bool>(
                        selector: (state) => state.isStaff,
                        builder: (context, isStaff) {
                          return SwitchListTile(
                            title: Text(localizations.staffMemberLabel),
                            value: isStaff,
                            inactiveThumbColor: colorScheme.onSurfaceVariant,
                            onChanged: (value) => context.read<ManageUserCubit>().onIsStaffChanged(value),
                          );
                        },
                      ),
                      BlocSelector<ManageUserCubit, ManageUserState, bool>(
                        selector: (state) => state.isSuperuser,
                        builder: (context, isSuperuser) {
                          return SwitchListTile(
                            title: Text(localizations.superuserLabel),
                            value: isSuperuser,
                            inactiveThumbColor: colorScheme.onSurfaceVariant,
                            onChanged: (value) => context.read<ManageUserCubit>().onIsSuperuserChanged(value),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UserAvatarPicker extends StatelessWidget {
  const _UserAvatarPicker({this.avatar, this.file, required this.onSelectAvatar, required this.onRemoveAvatar});

  final FileAttachment? avatar;
  final XFile? file;
  final VoidCallback onSelectAvatar;
  final VoidCallback onRemoveAvatar;

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final localizations = context.localizations;

    Widget child;
    if (file != null) {
      child = Image.file(File(file!.path), fit: BoxFit.cover, width: 120, height: 120);
    } else if (avatar != null) {
      child = OtherUserAvatarView(avatarUrl: avatar?.file, name: '', size: 120);
    } else {
      child = InkWell(
        onTap: onSelectAvatar,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: Spacing.small,
          children: [
            const SvgIcon(SvgIcons.camera),
            Text(
              localizations.uploadPhotoLabel,
              style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      );
    }

    return Column(
      spacing: Spacing.small,
      children: [
        Material(
          type: MaterialType.circle,
          color: colorScheme.surfaceContainerHighest,
          clipBehavior: Clip.antiAlias,
          child: SizedBox(height: 120, width: 120, child: child),
        ),
        if (avatar != null || file != null)
          OutlinedButton.icon(
            style: OutlinedButtonErrorStyle(context, visualDensity: VisualDensity.comfortable, expanded: false),
            onPressed: onRemoveAvatar,
            icon: const SvgIcon(SvgIcons.delete),
            label: Text(localizations.deleteAvatarButtonLabel),
          ),
      ],
    );
  }
}
