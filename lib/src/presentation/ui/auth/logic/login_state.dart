import 'package:equatable/equatable.dart';
import 'package:formz/formz.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';

class LoginState extends Equatable with FormzMixin {
  const LoginState({
    this.usernameInput = const UsernameInput.pure(),
    this.passwordInput = const UserPasswordInput.pure(),
    this.status = const ProgressStatus.initial(),
  });

  final UsernameInput usernameInput;
  final UserPasswordInput passwordInput;
  final ProgressStatus<UserData> status;

  @override
  List<Object?> get props => [usernameInput, passwordInput, status];

  @override
  List<FormzInput<Object, Object?>> get inputs => [usernameInput, passwordInput];

  LoginState copyWith({
    UsernameInput? usernameInput,
    UserPasswordInput? passwordInput,
    ProgressStatus<UserData>? status,
  }) {
    return LoginState(
      usernameInput: usernameInput ?? this.usernameInput,
      passwordInput: passwordInput ?? this.passwordInput,
      status: status ?? this.status,
    );
  }
}

enum UsernameInputError { required }

class UsernameInput extends FormzInput<String, UsernameInputError> {
  const UsernameInput.pure([String? initialValue]) : super.pure(initialValue ?? '');

  const UsernameInput.dirty(super.value) : super.dirty();

  @override
  UsernameInputError? validator(String value) {
    if (value.isEmpty) return UsernameInputError.required;
    return null;
  }
}

enum UserPasswordInputError { required }

class UserPasswordInput extends FormzInput<String, UserPasswordInputError> {
  const UserPasswordInput.pure([String? initialValue]) : super.pure(initialValue ?? '');

  const UserPasswordInput.dirty(super.value) : super.dirty();

  @override
  UserPasswordInputError? validator(String value) {
    if (value.isEmpty) return UserPasswordInputError.required;
    return null;
  }
}
