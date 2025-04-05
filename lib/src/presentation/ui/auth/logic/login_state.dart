import 'package:equatable/equatable.dart';
import 'package:formz/formz.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/utils/utils.dart';

class LoginState extends Equatable with FormzMixin {
  const LoginState({
    this.usernameInput = const UsernameInput.pure(),
    this.passwordInput = const UserPasswordInput.pure(),
    this.status = const ProgressStatus.initial(),
  });

  final UsernameInput usernameInput;
  final UserPasswordInput passwordInput;
  final ProgressStatus<UserProfileData> status;

  @override
  List<Object?> get props => [usernameInput, passwordInput, status];

  @override
  List<FormzInput<Object, Object?>> get inputs => [usernameInput, passwordInput];

  LoginState copyWith({
    UsernameInput? usernameInput,
    UserPasswordInput? passwordInput,
    ProgressStatus<UserProfileData>? status,
  }) {
    return LoginState(
      usernameInput: usernameInput ?? this.usernameInput,
      passwordInput: passwordInput ?? this.passwordInput,
      status: status ?? this.status,
    );
  }
}
