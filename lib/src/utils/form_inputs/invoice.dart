import 'package:formz/formz.dart';
import 'package:melegush/src/utils/utils.dart';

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

enum InvoiceCustomerInputError { required }

class InvoiceCustomerInput extends FormzInput<int?, InvoiceCustomerInputError> {
  const InvoiceCustomerInput.pure() : super.pure(null);

  const InvoiceCustomerInput.dirty(super.value) : super.dirty();

  @override
  InvoiceCustomerInputError? validator(int? value) {
    if (value == null) return InvoiceCustomerInputError.required;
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

enum InvoiceDescriptionInputError { required }

class InvoiceDescriptionInput extends FormzInput<String, InvoiceDescriptionInputError> {
  const InvoiceDescriptionInput.pure() : super.pure('');

  const InvoiceDescriptionInput.dirty(super.value) : super.dirty();

  @override
  InvoiceDescriptionInputError? validator(String value) {
    if (value.trim().isEmpty) return InvoiceDescriptionInputError.required;
    return null;
  }
}

enum InvoicePriceInputError { required, invalid }

class InvoicePriceInput extends FormzInput<String, InvoicePriceInputError> {
  const InvoicePriceInput.pure() : super.pure('');

  const InvoicePriceInput.dirty(super.value) : super.dirty();

  @override
  InvoicePriceInputError? validator(String value) {
    if (value.trim().isEmpty) return InvoicePriceInputError.required;
    if (value.toDouble() <= 0) return InvoicePriceInputError.invalid;
    return null;
  }
}
