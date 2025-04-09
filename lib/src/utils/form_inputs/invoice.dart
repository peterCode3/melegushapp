import 'package:formz/formz.dart';

enum InvoiceNameInputError { required }

class InvoiceNameInput extends FormzInput<String, InvoiceNameInputError> {
  const InvoiceNameInput.pure() : super.pure('');

  const InvoiceNameInput.dirty(super.value) : super.dirty();

  @override
  InvoiceNameInputError? validator(String value) {
    if (value.trim().isEmpty) return InvoiceNameInputError.required;
    return null;
  }
}

enum InvoiceDateTimeInputError { required }

class InvoiceDateTimeInput extends FormzInput<DateTime?, InvoiceDateTimeInputError> {
  const InvoiceDateTimeInput.pure() : super.pure(null);

  const InvoiceDateTimeInput.dirty(super.value) : super.dirty();

  @override
  InvoiceDateTimeInputError? validator(DateTime? value) {
    if (value == null) return InvoiceDateTimeInputError.required;
    return null;
  }
}

enum InvoiceTemplateInputError { required }

class InvoiceTemplateInput extends FormzInput<String?, InvoiceTemplateInputError> {
  const InvoiceTemplateInput.pure() : super.pure(null);

  const InvoiceTemplateInput.dirty(super.value) : super.dirty();

  @override
  InvoiceTemplateInputError? validator(String? value) {
    if (value == null) return InvoiceTemplateInputError.required;
    return null;
  }
}

enum InvoiceHeaderInputError { required }

class InvoiceHeaderInput extends FormzInput<String, InvoiceHeaderInputError> {
  const InvoiceHeaderInput.pure() : super.pure('');

  const InvoiceHeaderInput.dirty(super.value) : super.dirty();

  @override
  InvoiceHeaderInputError? validator(String value) {
    if (value.trim().isEmpty) return InvoiceHeaderInputError.required;
    return null;
  }
}

enum InvoiceFooterInputError { required }

class InvoiceFooterInput extends FormzInput<String, InvoiceFooterInputError> {
  const InvoiceFooterInput.pure() : super.pure('');

  const InvoiceFooterInput.dirty(super.value) : super.dirty();

  @override
  InvoiceFooterInputError? validator(String value) {
    if (value.trim().isEmpty) return InvoiceFooterInputError.required;
    return null;
  }
}
