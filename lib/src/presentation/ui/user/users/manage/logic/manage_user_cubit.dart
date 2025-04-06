import 'package:flutter/foundation.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/utils/utils.dart';

import 'manage_user_state.dart';

final class ManageUserCubit extends BaseCubit<ManageUserState> {
  ManageUserCubit({
    this.userId,
    this.userData,
    required LoadingHandler loadingHandler,
    required PermissionHandler photosPermissionHandler,
    required PermissionHandler cameraPermissionHandler,
    required this.userRepository,
  }) : _loadingHandler = loadingHandler,
       _photosPermissionHandler = photosPermissionHandler,
       _cameraPermissionHandler = cameraPermissionHandler,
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
           isActive: userData?.isActive ?? true,
           isSuperuser: userData?.isSuperuser ?? false,
           isStaff: userData?.isStaff ?? false,
         ),
       );

  final int? userId;
  final UserData? userData;
  final LoadingHandler _loadingHandler;
  final PermissionHandler _photosPermissionHandler;
  final PermissionHandler _cameraPermissionHandler;
  @protected
  final UserRepository userRepository;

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

  Future<void> save() async {
    if (state.isNotValid) return;

    try {
      emit(state.copyWith(status: const ProgressStatus.processing()));
      final result = await processRequest(
        () => userRepository.createUpdateUser(
          id: userId,
          firstName: state.firstNameInput.value,
          lastName: state.lastNameInput.value,
          username: state.usernameInput.value,
          email: state.emailAddressInput.value,
          phone: state.phoneNumberInput.value,
          password:
              state.isEdit
                  ? (state.passwordInput.isValid ? state.passwordInput.value : null)
                  : state.passwordInput.value,
          isActive: state.isActive,
          isSuperuser: state.isSuperuser,
          isStaff: state.isStaff,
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
