import 'package:cross_file/cross_file.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart' hide XFile;
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/generated/l10n.dart';
import 'package:melegush/src/utils/utils.dart';

import 'manage_user_state.dart';

final class ManageUserCubit extends BaseCubit<ManageUserState> {
  ManageUserCubit({
    this.userId,
    this.userData,
    required LoadingHandler loadingHandler,
    required PermissionHandler photosPermissionHandler,
    required this.userRepository,
  }) : _loadingHandler = loadingHandler,
       _photosPermissionHandler = photosPermissionHandler,
       super(
         ManageUserState(
           isEdit: userId != null,
           firstNameInput:
               userData == null ? const UserFirstNameInput.pure() : UserFirstNameInput.dirty(userData.firstName),
           lastNameInput:
               userData == null ? const UserLastNameInput.pure() : UserLastNameInput.dirty(userData.lastName),
           usernameInput: userData == null ? const UsernameInput.pure() : UsernameInput.dirty(userData.username),
           emailAddressInput:
               userData == null ? const EmailAddressInput.pure() : EmailAddressInput.dirty(userData.email),
           phoneNumberInput: userData == null ? const PhoneNumberInput.pure() : PhoneNumberInput.dirty(userData.phone),
           passwordInput: const PasswordInput.pure(),
           groups: userData?.groups ?? [],
           isActive: userData?.isActive ?? true,
           isSuperuser: userData?.isSuperuser ?? false,
           isStaff: userData?.isStaff ?? false,
           avatar: Optional(userData?.avatar),
         ),
       );

  final int? userId;
  final UserData? userData;
  final LoadingHandler _loadingHandler;
  final PermissionHandler _photosPermissionHandler;
  @protected
  final UserRepository userRepository;
  final ImagePicker _imagePicker = ImagePicker();

  Future<void> fetchFormData() async {
    final result = await processRequest(
      () => userRepository.getUsersFormData(userId),
      loadingHandler: (loading) => emit(state.copyWith(formData: state.formData.copyWith(loading: loading))),
      errorHandler: (error, stackTrace) => emit(state.copyWith(formData: state.formData.copyWith(error: error))),
    );
    if (result != null) {
      emit(state.copyWith(formData: DataState(data: result)));
    }
  }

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

  void onPasswordChanged(String value) {
    emit(state.copyWith(passwordInput: PasswordInput.dirty(value)));
  }

  void onIsActiveChanged(bool value) {
    emit(state.copyWith(isActive: value));
  }

  void onIsSuperuserChanged(bool value) {
    emit(state.copyWith(isSuperuser: value));
  }

  void onIsStaffChanged(bool value) {
    emit(state.copyWith(isStaff: value));
  }

  void onGroupsSelected(List<GroupData> groups) {
    emit(state.copyWith(groups: groups));
  }

  void onGroupRemoved(int groupId) {
    final groups = [...state.groups];
    groups.removeWhere((element) => element.id == groupId);
    emit(state.copyWith(groups: groups));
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
      final result = await processRequest(
        () => userRepository.createUpdateUser(
          id: userId,
          firstName: state.firstNameInput.value.trim(),
          lastName: state.lastNameInput.value.trim(),
          username: state.usernameInput.value.trim(),
          email: state.emailAddressInput.value.trim(),
          phone: state.phoneNumberInput.value.trim(),
          password:
              state.isEdit
                  ? (state.passwordInput.isValid ? state.passwordInput.value.trim() : null)
                  : state.passwordInput.value.trim(),
          isActive: state.isActive,
          isSuperuser: state.isSuperuser,
          isStaff: state.isStaff,
          avatarFile: state.avatarFile.value,
          avatarId: state.avatar.value?.id,
          groups: state.groups.map((e) => e.id).toList(),
        ),
        loadingHandler: _loadingHandler.handleLoading,
        throwOnError: true,
      );
      if (result != null) {
        emit(state.copyWith(status: ProgressStatus.success(result)));
      }
    } catch (error, stackTrace) {
      emit(state.copyWith(status: ProgressStatus.failed(error)));
      handleError(error, stackTrace);
    }
  }
}
