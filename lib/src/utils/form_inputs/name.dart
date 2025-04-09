import 'package:flutter/material.dart';
import 'package:formz/formz.dart';

enum UserFirstNameInputError { required }

class UserFirstNameInput extends FormzInput<String, UserFirstNameInputError> {
  const UserFirstNameInput.pure() : super.pure('');

  const UserFirstNameInput.dirty(super.value) : super.dirty();

  @override
  UserFirstNameInputError? validator(String value) {
    if (value.trim().isEmpty) return UserFirstNameInputError.required;
    return null;
  }
}

extension UserFirstNameInputExtension on UserFirstNameInputError {
  String getErrorMessage(BuildContext context) {
    return switch (this) {
      UserFirstNameInputError.required => 'First name is required!',
    };
  }
}

class UserLastNameInput extends FormzInput<String, Null> {
  const UserLastNameInput.pure() : super.pure('');

  const UserLastNameInput.dirty(super.value) : super.dirty();

  @override
  Null validator(String value) {
    return null;
  }
}
