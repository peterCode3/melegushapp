import 'package:cross_file/cross_file.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart' hide XFile;
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/utils/utils.dart';

import 'edit_profile_state.dart';

final class EditProfileCubit extends BaseCubit<EditProfileState> {
  EditProfileCubit({
    required this.userData,
    required LoadingHandler loadingHandler,
    required PermissionHandler photosPermissionHandler,
    required this.authRepository,
  }) : _loadingHandler = loadingHandler,
       _photosPermissionHandler = photosPermissionHandler,
       super(
         EditProfileState(
           firstNameInput: UserFirstNameInput.dirty(userData.firstName),
           lastNameInput: UserLastNameInput.dirty(userData.lastName),
           usernameInput: UsernameInput.dirty(userData.username),
           emailAddressInput: EmailAddressInput.dirty(userData.email),
           phoneNumberInput: PhoneNumberInput.dirty(userData.phone),
           avatar: Optional(userData.avatar),
         ),
       );

  final UserProfileData userData;
  final LoadingHandler _loadingHandler;
  final PermissionHandler _photosPermissionHandler;
  @protected
  final AuthRepository authRepository;
  final ImagePicker _imagePicker = ImagePicker();

  void onFirstNameChanged(String value) {
    emit(state.copyWith(firstNameInput: UserFirstNameInput.dirty(value)));
  }

  void onLastNameChanged(String value) {
    emit(state.copyWith(lastNameInput: UserLastNameInput.dirty(value)));
  }

  void onUsernameChanged(String value) {
    emit(state.copyWith(usernameInput: UsernameInput.dirty(value)));
  }

  void onEmailAddressChanged(String value) {
    emit(state.copyWith(emailAddressInput: EmailAddressInput.dirty(value)));
  }

  void onPhoneNumberChanged(String value) {
    emit(state.copyWith(phoneNumberInput: PhoneNumberInput.dirty(value)));
  }

  Future<void> chooseAvatar() async {
    final permissionResult = await _photosPermissionHandler.resolvePermission();
    if (permissionResult) {
      XFile? file = await _imagePicker.pickImage(source: ImageSource.gallery, maxWidth: 840, imageQuality: 75);
      if (file != null) {
        final fileSizeInBytes = await file.length();
        final fileSizeInMB = fileSizeInBytes / (1024 * 1024);
        if (fileSizeInMB > 3) {
          addError(RequestProcessingException(message: AppLocalizations.current.errorAvatarFileSizeLimit));
          return;
        }

        emit(state.copyWith(avatarFile: Optional(file)));
      }
    }
  }

  Future<void> removeAvatar() async {
    emit(state.copyWith(avatarFile: const Optional.empty(), avatar: const Optional.empty()));
  }

  Future<void> save() async {
    if (state.isNotValid) return;

    try {
      emit(state.copyWith(status: const ProgressStatus.processing()));
      await processRequest(
        () => authRepository.updateUserProfile(
          firstName: state.firstNameInput.value,
          lastName: state.lastNameInput.value,
          username: state.usernameInput.value,
          email: state.emailAddressInput.value,
          phone: state.phoneNumberInput.value,
          avatarFile: state.avatarFile.value,
          avatarId: state.avatar.value?.id,
        ),
        loadingHandler: _loadingHandler.handleLoading,
        throwOnError: true,
      );
      final result = userData.copyWith(
        firstName: state.firstNameInput.value,
        lastName: state.lastNameInput.value,
        fullName: [state.firstNameInput.value, state.lastNameInput.value].join(' ').trim(),
        username: state.usernameInput.value,
        email: state.emailAddressInput.value,
        phone: state.phoneNumberInput.value,
      );
      emit(state.copyWith(status: ProgressStatus.success(result)));
    } catch (error, stackTrace) {
      emit(state.copyWith(status: ProgressStatus.failed(error)));
      handleError(error, stackTrace);
    }
  }
}
