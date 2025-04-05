import 'package:flutter/foundation.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/data/repository/user_repository.dart';
import 'package:melegush/src/utils/utils.dart';

import 'change_password_state.dart';

base class ChangePasswordCubit extends BaseCubit<ChangePasswordState> {
  ChangePasswordCubit({required this.authRepository, required LoadingHandler loadingHandler})
    : _loadingHandler = loadingHandler,
      super(const ChangePasswordState());

  @protected
  final AuthRepository authRepository;
  final LoadingHandler _loadingHandler;

  void onOldPasswordChanged(String value) {
    emit(state.copyWith(oldPasswordInput: UserPasswordInput.dirty(value)));
  }

  void onPasswordChanged(String value) {
    emit(state.copyWith(passwordInput: PasswordInput.dirty(value)));
  }

  void onConfirmPasswordChanged(String value) {
    emit(state.copyWith(confirmPasswordInput: ConfirmPasswordInput.dirty(value)));
  }

  Future<void> onSave() async {
    if (state.isNotValid) return;

    try {
      emit(state.copyWith(status: const ProgressStatus.processing()));
      await processRequest(
        () => authRepository.changePassword(
          oldPassword: state.oldPasswordInput.value,
          newPassword: state.passwordInput.value,
          confirmPassword: state.confirmPasswordInput.value,
        ),
        loadingHandler: _loadingHandler.handleLoading,
        throwOnError: true,
      );
      emit(state.copyWith(status: const ProgressStatus.success(true)));
    } catch (error, stackTrace) {
      emit(state.copyWith(status: ProgressStatus.failed(error)));
      handleError(error, stackTrace);
    }
  }
}
