import 'package:equatable/equatable.dart';
import 'package:formz/formz.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';

class EditLogisticInvoiceState extends Equatable with FormzMixin {
  const EditLogisticInvoiceState({
    this.nameInput = const LogisticInvoiceNameInput.pure(),
    this.templateInput = const LogisticInvoiceTemplateInput.pure(),
    this.dateTimeInput = const LogisticInvoiceDateTimeInput.pure(),
    this.consigneeInput = const LogisticInvoiceConsigneeInput.pure(),
    this.destinationInput = const LogisticInvoiceDestinationInput.pure(),
    this.headerInput = const LogisticInvoiceHeaderInput.pure(),
    this.footerInput = const LogisticInvoiceFooterInput.pure(),
    this.status = const ProgressStatus.initial(),
    this.formData = const DataState(),
    this.vehicles = const [],
  });

  final LogisticInvoiceNameInput nameInput;
  final LogisticInvoiceTemplateInput templateInput;
  final LogisticInvoiceDateTimeInput dateTimeInput;
  final LogisticInvoiceConsigneeInput consigneeInput;
  final LogisticInvoiceDestinationInput destinationInput;
  final LogisticInvoiceHeaderInput headerInput;
  final LogisticInvoiceFooterInput footerInput;
  final ProgressStatus<bool> status;
  final DataState<LogisticInvoiceFormData> formData;
  final List<LogisticVehicleData> vehicles;

  @override
  List<Object?> get props => [
    nameInput,
    templateInput,
    dateTimeInput,
    consigneeInput,
    destinationInput,
    headerInput,
    footerInput,
    status,
    formData,
    vehicles,
  ];

  @override
  List<FormzInput<Object?, Object?>> get inputs => [
    nameInput,
    templateInput,
    dateTimeInput,
    consigneeInput,
    destinationInput,
    headerInput,
    footerInput,
  ];

  EditLogisticInvoiceState copyWith({
    LogisticInvoiceNameInput? nameInput,
    LogisticInvoiceTemplateInput? templateInput,
    LogisticInvoiceDateTimeInput? dateTimeInput,
    LogisticInvoiceConsigneeInput? consigneeInput,
    LogisticInvoiceDestinationInput? destinationInput,
    LogisticInvoiceHeaderInput? headerInput,
    LogisticInvoiceFooterInput? footerInput,
    ProgressStatus<bool>? status,
    DataState<LogisticInvoiceFormData>? formData,
    List<LogisticVehicleData>? vehicles,
  }) {
    return EditLogisticInvoiceState(
      nameInput: nameInput ?? this.nameInput,
      templateInput: templateInput ?? this.templateInput,
      dateTimeInput: dateTimeInput ?? this.dateTimeInput,
      consigneeInput: consigneeInput ?? this.consigneeInput,
      destinationInput: destinationInput ?? this.destinationInput,
      headerInput: headerInput ?? this.headerInput,
      footerInput: footerInput ?? this.footerInput,
      status: status ?? this.status,
      formData: formData ?? this.formData,
      vehicles: vehicles ?? this.vehicles,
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

enum LogisticInvoiceDateTimeInputError { required }

class LogisticInvoiceDateTimeInput extends FormzInput<DateTime?, LogisticInvoiceDateTimeInputError> {
  const LogisticInvoiceDateTimeInput.pure() : super.pure(null);

  const LogisticInvoiceDateTimeInput.dirty(super.value) : super.dirty();

  @override
  LogisticInvoiceDateTimeInputError? validator(DateTime? value) {
    if (value == null) return LogisticInvoiceDateTimeInputError.required;
    return null;
  }
}

enum LogisticInvoiceConsigneeInputError { required }

class LogisticInvoiceConsigneeInput extends FormzInput<String, LogisticInvoiceConsigneeInputError> {
  const LogisticInvoiceConsigneeInput.pure() : super.pure('');

  const LogisticInvoiceConsigneeInput.dirty(super.value) : super.dirty();

  @override
  LogisticInvoiceConsigneeInputError? validator(String value) {
    if (value.trim().isEmpty) return LogisticInvoiceConsigneeInputError.required;
    return null;
  }
}

enum LogisticInvoiceDestinationInputError { required }

class LogisticInvoiceDestinationInput extends FormzInput<String, LogisticInvoiceDestinationInputError> {
  const LogisticInvoiceDestinationInput.pure() : super.pure('');

  const LogisticInvoiceDestinationInput.dirty(super.value) : super.dirty();

  @override
  LogisticInvoiceDestinationInputError? validator(String value) {
    if (value.trim().isEmpty) return LogisticInvoiceDestinationInputError.required;
    return null;
  }
}

enum LogisticInvoiceHeaderInputError { required }

class LogisticInvoiceHeaderInput extends FormzInput<String, LogisticInvoiceHeaderInputError> {
  const LogisticInvoiceHeaderInput.pure() : super.pure('');

  const LogisticInvoiceHeaderInput.dirty(super.value) : super.dirty();

  @override
  LogisticInvoiceHeaderInputError? validator(String value) {
    if (value.trim().isEmpty) return LogisticInvoiceHeaderInputError.required;
    return null;
  }
}

enum LogisticInvoiceFooterInputError { required }

class LogisticInvoiceFooterInput extends FormzInput<String, LogisticInvoiceFooterInputError> {
  const LogisticInvoiceFooterInput.pure() : super.pure('');

  const LogisticInvoiceFooterInput.dirty(super.value) : super.dirty();

  @override
  LogisticInvoiceFooterInputError? validator(String value) {
    if (value.trim().isEmpty) return LogisticInvoiceFooterInputError.required;
    return null;
  }
}
