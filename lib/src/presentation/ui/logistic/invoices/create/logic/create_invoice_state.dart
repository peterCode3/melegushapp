import 'package:cross_file/cross_file.dart';
import 'package:equatable/equatable.dart';
import 'package:formz/formz.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';

class CreateLogisticInvoiceState extends Equatable with FormzMixin {
  const CreateLogisticInvoiceState({
    this.nameInput = const LogisticInvoiceNameInput.pure(),
    this.templateInput = const LogisticInvoiceTemplateInput.pure(),
    this.status = const ProgressStatus.initial(),
    this.formData = const DataState(),
  });

  final LogisticInvoiceNameInput nameInput;
  final LogisticInvoiceTemplateInput templateInput;
  final ProgressStatus<LogisticInvoiceData> status;
  final DataState<LogisticInvoiceFormData> formData;

  @override
  List<Object?> get props => [nameInput, templateInput, status, formData];

  @override
  List<FormzInput<Object?, Object?>> get inputs => [nameInput, templateInput];

  CreateLogisticInvoiceState copyWith({
    LogisticInvoiceNameInput? nameInput,
    LogisticInvoiceTemplateInput? templateInput,
    ProgressStatus<LogisticInvoiceData>? status,
    DataState<LogisticInvoiceFormData>? formData,
  }) {
    return CreateLogisticInvoiceState(
      nameInput: nameInput ?? this.nameInput,
      templateInput: templateInput ?? this.templateInput,
      status: status ?? this.status,
      formData: formData ?? this.formData,
    );
  }
}

enum LogisticInvoiceNameInputError { required }

class LogisticInvoiceNameInput extends FormzInput<String, LogisticInvoiceNameInputError> {
  const LogisticInvoiceNameInput.pure() : super.pure('');

  const LogisticInvoiceNameInput.dirty(super.value) : super.dirty();

  @override
  LogisticInvoiceNameInputError? validator(String value) {
    if (value.trim().isEmpty) return LogisticInvoiceNameInputError.required;
    return null;
  }
}

enum LogisticInvoiceTemplateInputError { required }

class LogisticInvoiceTemplateInput extends FormzInput<String?, LogisticInvoiceTemplateInputError> {
  const LogisticInvoiceTemplateInput.pure() : super.pure(null);

  const LogisticInvoiceTemplateInput.dirty(super.value) : super.dirty();

  @override
  LogisticInvoiceTemplateInputError? validator(String? value) {
    if (value == null) return LogisticInvoiceTemplateInputError.required;
    return null;
  }
}
