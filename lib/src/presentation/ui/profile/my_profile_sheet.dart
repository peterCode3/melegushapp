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
import 'package:melegush/src/presentation/logic/user_profile.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

import 'my_profile/edit_profile_cubit.dart';
import 'my_profile/edit_profile_state.dart';

class MyProfileSheet extends StatelessWidget {
  const MyProfileSheet({super.key});

  Future<void> _onStatusChanged(BuildContext context, MyProfileState state) async {
    if (state.status case ProgressStatusSuccess<UserProfileData>(result: UserProfileData profileData)) {
      showSuccessMessage(context: context, content: context.localizations.profileUpdateSuccessMessage);
      context.read<UserProfileBloc>().add(UserProfileUpdated(profileData));
      context.navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final userProfileData = context.read<UserProfileBloc>().state.data!;
    return BlocProvider(
      create: (context) {
        return MyProfileCubit(
          userData: userProfileData,
          loadingHandler: LoadingDialogHandler(context: context),
          photosPermissionHandler: PhotosPermissionHandler(context),
          authRepository: RepositoryProvider.of(context),
        );
      },
      child: BlocListener<MyProfileCubit, MyProfileState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: _onStatusChanged,
        child: const _MyProfileView(),
      ),
    );
  }
}

class _MyProfileView extends StatelessWidget {
  const _MyProfileView();

  @override
  Widget build(BuildContext context) {
    final localizations = context.localizations;

    return BottomSheetLayout(
      header: BottomSheetHeader(title: Text(localizations.myProfileModalTitle)),
      bottom: BottomPersistenceBar(
        children: [
          BlocSelector<MyProfileCubit, MyProfileState, bool>(
            selector: (state) => !state.isPure && state.isValid,
            builder: (context, isValid) {
              return ElevatedButton(
                style: ElevatedButtonPrimaryStyle(context),
                onPressed: isValid ? () => context.read<MyProfileCubit>().save() : null,
                child: Text(localizations.updateButtonLabel),
              );
            },
          ),
        ],
      ),
      content: const _MyProfileForm(),
    );
  }
}

class _MyProfileForm extends StatefulWidget {
  const _MyProfileForm();

  @override
  State<_MyProfileForm> createState() => _MyProfileFormState();
}

class _MyProfileFormState extends State<_MyProfileForm> {
  late final TextEditingController _firsNameController;
  late final TextEditingController _lastNameController;
  late final TextEditingController _usernameController;
  late final TextEditingController _emailAddressController;
  late final TextEditingController _phoneNumberController;

  @override
  void initState() {
    super.initState();
    final state = context.read<MyProfileCubit>().state;
    _firsNameController = TextEditingController(text: state.firstNameInput.value);
    _lastNameController = TextEditingController(text: state.lastNameInput.value);
    _usernameController = TextEditingController(text: state.usernameInput.value);
    _emailAddressController = TextEditingController(text: state.emailAddressInput.value);
    _phoneNumberController = TextEditingController(text: state.phoneNumberInput.value);
  }

  @override
  void dispose() {
    _firsNameController.dispose();
    _lastNameController.dispose();
    _usernameController.dispose();
    _emailAddressController.dispose();
    _phoneNumberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = context.localizations;

    return SingleChildScrollView(
      child: SafeArea(
        minimum: const EdgeInsets.all(Spacing.normal),
        child: Column(
          spacing: Spacing.normal,
          children: [
            Center(
              child: Builder(
                builder: (context) {
                  return _UserAvatarPicker(
                    avatar: context.select<MyProfileCubit, FileAttachment?>((cubit) => cubit.state.avatar.value),
                    file: context.select<MyProfileCubit, XFile?>((cubit) => cubit.state.avatarFile.value),
                    onSelectAvatar: () => context.read<MyProfileCubit>().chooseAvatar(),
                    onRemoveAvatar: () => context.read<MyProfileCubit>().removeAvatar(),
                  );
                },
              ),
            ),
            Column(
              spacing: Spacing.normal,
              children: [
                BlocSelector<MyProfileCubit, MyProfileState, UserFirstNameInput>(
                  selector: (state) => state.firstNameInput,
                  builder: (context, firstNameInput) {
                    return InputFieldDecoration(
                      labelText: localizations.firstNameFieldLabel,
                      child: TextFormField(
                        controller: _firsNameController,
                        keyboardType: TextInputType.name,
                        textInputAction: TextInputAction.next,
                        onChanged: (value) => context.read<MyProfileCubit>().onFirstNameChanged(value),
                        decoration: InputDecoration(
                          hintText: localizations.firstNameFieldHint,
                          errorText: firstNameInput.displayError?.getErrorMessage(context),
                        ),
                      ),
                    );
                  },
                ),
                BlocSelector<MyProfileCubit, MyProfileState, UserLastNameInput>(
                  selector: (state) => state.lastNameInput,
                  builder: (context, state) {
                    return InputFieldDecoration(
                      labelText: localizations.lastNameFieldLabel,
                      child: TextFormField(
                        controller: _lastNameController,
                        keyboardType: TextInputType.name,
                        textInputAction: TextInputAction.next,
                        onChanged: (value) => context.read<MyProfileCubit>().onLastNameChanged(value),
                        decoration: InputDecoration(hintText: localizations.lastNameFieldHint),
                      ),
                    );
                  },
                ),
                BlocSelector<MyProfileCubit, MyProfileState, UsernameInput>(
                  selector: (state) => state.usernameInput,
                  builder: (context, state) {
                    return InputFieldDecoration(
                      labelText: localizations.usernameFieldLabel,
                      child: TextFormField(
                        controller: _usernameController,
                        readOnly: true,
                        keyboardType: TextInputType.none,
                        textInputAction: TextInputAction.none,
                        autofillHints: {AutofillHints.newUsername},
                        onChanged: (value) => context.read<MyProfileCubit>().onUsernameChanged(value),
                        decoration: InputDecoration(
                          hintText: localizations.usernameFieldHint,
                          errorText: state.displayError?.getErrorMessage(context),
                        ),
                      ),
                    );
                  },
                ),
                BlocSelector<MyProfileCubit, MyProfileState, EmailAddressInput>(
                  selector: (state) => state.emailAddressInput,
                  builder: (context, state) {
                    return InputFieldDecoration(
                      labelText: localizations.emailAddressFieldLabel,
                      child: TextFormField(
                        controller: _emailAddressController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        onChanged: (value) => context.read<MyProfileCubit>().onEmailAddressChanged(value),
                        decoration: InputDecoration(
                          hintText: localizations.emailAddressFieldHint,
                          errorText: state.displayError?.getErrorMessage(context),
                        ),
                      ),
                    );
                  },
                ),
                BlocSelector<MyProfileCubit, MyProfileState, PhoneNumberInput>(
                  selector: (state) => state.phoneNumberInput,
                  builder: (context, state) {
                    return InputFieldDecoration(
                      labelText: localizations.phoneNumberFieldLabel,
                      child: TextFormField(
                        controller: _phoneNumberController,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        onChanged: (value) => context.read<MyProfileCubit>().onPhoneNumberChanged(value),
                        decoration: InputDecoration(
                          hintText: localizations.phoneNumberFieldHint,
                          errorText: state.displayError?.getErrorMessage(context),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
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
