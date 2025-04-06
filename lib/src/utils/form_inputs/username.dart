import 'package:flutter/material.dart';
import 'package:formz/formz.dart';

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

extension UsernameInputExtension on UsernameInputError {
  String getErrorMessage(BuildContext context) {
    return switch (this) {
      UsernameInputError.required => 'Username is required!',
    };
  }
}
