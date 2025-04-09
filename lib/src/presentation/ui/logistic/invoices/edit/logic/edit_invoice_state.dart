import 'package:equatable/equatable.dart';
import 'package:formz/formz.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/utils/utils.dart';

class EditLogisticInvoiceState extends Equatable with FormzMixin {
  const EditLogisticInvoiceState({
    this.nameInput = const InvoiceNameInput.pure(),
    this.templateInput = const InvoiceTemplateInput.pure(),
    this.dateTimeInput = const InvoiceDateTimeInput.pure(),
    this.consigneeInput = const LogisticInvoiceConsigneeInput.pure(),
    this.destinationInput = const LogisticInvoiceDestinationInput.pure(),
    this.headerInput = const InvoiceHeaderInput.pure(),
    this.footerInput = const InvoiceFooterInput.pure(),
    this.status = const ProgressStatus.initial(),
    this.formData = const DataState(),
    this.vehicles = const [],
  });

  final InvoiceNameInput nameInput;
  final InvoiceTemplateInput templateInput;
  final InvoiceDateTimeInput dateTimeInput;
  final LogisticInvoiceConsigneeInput consigneeInput;
  final LogisticInvoiceDestinationInput destinationInput;
  final InvoiceHeaderInput headerInput;
  final InvoiceFooterInput footerInput;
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
    InvoiceNameInput? nameInput,
    InvoiceTemplateInput? templateInput,
    InvoiceDateTimeInput? dateTimeInput,
    LogisticInvoiceConsigneeInput? consigneeInput,
    LogisticInvoiceDestinationInput? destinationInput,
    InvoiceHeaderInput? headerInput,
    InvoiceFooterInput? footerInput,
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
