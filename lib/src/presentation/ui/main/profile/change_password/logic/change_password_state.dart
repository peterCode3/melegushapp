import 'package:equatable/equatable.dart';
import 'package:formz/formz.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/utils/utils.dart';

class ChangePasswordState extends Equatable with FormzMixin {
  const ChangePasswordState({
    this.oldPasswordInput = const UserPasswordInput.pure(),
    this.passwordInput = const PasswordInput.pure(),
    this.confirmPasswordInput = const ConfirmPasswordInput.pure(),
    this.status = const ProgressStatus.initial(),
  });

  final UserPasswordInput oldPasswordInput;
  final PasswordInput passwordInput;
  final ConfirmPasswordInput confirmPasswordInput;
  final ProgressStatus<bool> status;

  @override
  List<Object?> get props => [oldPasswordInput, passwordInput, confirmPasswordInput, status];

  @override
  List<FormzInput<Object, Object?>> get inputs => [oldPasswordInput, passwordInput, confirmPasswordInput];

  ChangePasswordState copyWith({
    UserPasswordInput? oldPasswordInput,
    PasswordInput? passwordInput,
    ConfirmPasswordInput? confirmPasswordInput,
    ProgressStatus<bool>? status,
  }) {
    return ChangePasswordState(
      oldPasswordInput: oldPasswordInput ?? this.oldPasswordInput,
      passwordInput: passwordInput ?? this.passwordInput,
      confirmPasswordInput: confirmPasswordInput ?? this.confirmPasswordInput,
      status: status ?? this.status,
    );
  }
}
