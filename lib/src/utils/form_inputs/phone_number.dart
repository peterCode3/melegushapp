import 'package:flutter/material.dart';
import 'package:formz/formz.dart';

enum PhoneNumberInputError { required, invalid }

class PhoneNumberInput extends FormzInput<String, PhoneNumberInputError> {
  const PhoneNumberInput.pure([String? initialValue]) : super.pure(initialValue ?? '');

  const PhoneNumberInput.dirty(super.value) : super.dirty();

  @override
  PhoneNumberInputError? validator(String value) {
    if (value.isEmpty) return PhoneNumberInputError.required;
    if (value.trim().length < 7) return PhoneNumberInputError.invalid;
    return null;
  }
}

extension PhoneNumberInputExtension on PhoneNumberInputError {
  String getErrorMessage(BuildContext context) {
    return switch (this) {
      PhoneNumberInputError.required => 'Phone number is required!',
      PhoneNumberInputError.invalid => 'Phone number must be at greater than 7 characters!',
    };
  }
}
