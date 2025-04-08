import 'package:cross_file/cross_file.dart';
import 'package:equatable/equatable.dart';
import 'package:formz/formz.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';

class EditShipmentState extends Equatable with FormzMixin {
  const EditShipmentState({
    this.typeInput = const ShipmentTypeInput.pure(),
    this.companyInput = const ShipmentCompanyInput.pure(),
    this.dateTimeInput = const ShipmentDateTimeInput.pure(),
    this.completeDateTimeInput = const ShipmentDateTimeInput.pure(),
    this.completed = false,
    this.status = const ProgressStatus.initial(),
    this.formData = const DataState(),
    this.vehicles = const [],
  });

  final ShipmentTypeInput typeInput;
  final ShipmentCompanyInput companyInput;
  final ShipmentDateTimeInput dateTimeInput;
  final ShipmentDateTimeInput completeDateTimeInput;
  final bool completed;

  final ProgressStatus<bool> status;
  final DataState<ShipmentFormData> formData;
  final List<LogisticVehicleData> vehicles;

  @override
  List<Object?> get props => [
    typeInput,
    companyInput,
    dateTimeInput,
    completeDateTimeInput,
    completed,
    status,
    formData,
    vehicles,
  ];

  @override
  List<FormzInput<Object?, Object?>> get inputs => [
    typeInput,
    companyInput,
    dateTimeInput,
    if (completed) completeDateTimeInput,
  ];

  EditShipmentState copyWith({
    ShipmentTypeInput? typeInput,
    ShipmentCompanyInput? companyInput,
    ShipmentDateTimeInput? dateTimeInput,
    ShipmentDateTimeInput? completeDateTimeInput,
    bool? completed,
    ProgressStatus<bool>? status,
    DataState<ShipmentFormData>? formData,
    List<LogisticVehicleData>? vehicles,
  }) {
    return EditShipmentState(
      typeInput: typeInput ?? this.typeInput,
      companyInput: companyInput ?? this.companyInput,
      dateTimeInput: dateTimeInput ?? this.dateTimeInput,
      completeDateTimeInput: completeDateTimeInput ?? this.completeDateTimeInput,
      completed: completed ?? this.completed,
      status: status ?? this.status,
      formData: formData ?? this.formData,
      vehicles: vehicles ?? this.vehicles,
    );
  }
}

enum ShipmentTypeInputError { required }

class ShipmentTypeInput extends FormzInput<int?, ShipmentTypeInputError> {
  const ShipmentTypeInput.pure() : super.pure(null);

  const ShipmentTypeInput.dirty(super.value) : super.dirty();

  @override
  ShipmentTypeInputError? validator(int? value) {
    if (value == null) return ShipmentTypeInputError.required;
    return null;
  }
}

enum ShipmentCompanyInputError { required }

class ShipmentCompanyInput extends FormzInput<int?, ShipmentCompanyInputError> {
  const ShipmentCompanyInput.pure() : super.pure(null);

  const ShipmentCompanyInput.dirty(super.value) : super.dirty();

  @override
  ShipmentCompanyInputError? validator(int? value) {
    if (value == null) return ShipmentCompanyInputError.required;
    return null;
  }
}

enum ShipmentDateTimeInputError { required }

class ShipmentDateTimeInput extends FormzInput<DateTime?, ShipmentDateTimeInputError> {
  const ShipmentDateTimeInput.pure() : super.pure(null);

  const ShipmentDateTimeInput.dirty(super.value) : super.dirty();

  @override
  ShipmentDateTimeInputError? validator(DateTime? value) {
    if (value == null) return ShipmentDateTimeInputError.required;
    return null;
  }
}

class ShipmentDocumentForm extends Equatable with FormzMixin {
  const ShipmentDocumentForm({
    this.nameInput = const ShipmentDocumentNameInput.pure(),
    this.attachmentFile = const Optional.empty(),
    this.attachment = const Optional.empty(),
  });

  final ShipmentDocumentNameInput nameInput;
  final Optional<XFile> attachmentFile;
  final Optional<FileAttachment> attachment;

  @override
  List<Object?> get props => [nameInput, attachmentFile, attachment];

  @override
  List<FormzInput<Object?, Object?>> get inputs => [nameInput];

  @override
  bool get isValid => super.isValid && (attachmentFile.value != null || attachment.value != null);
}

enum ShipmentDocumentNameInputError { required }

class ShipmentDocumentNameInput extends FormzInput<String, ShipmentDocumentNameInputError> {
  const ShipmentDocumentNameInput.pure() : super.pure('');

  const ShipmentDocumentNameInput.dirty(super.value) : super.dirty();

  @override
  ShipmentDocumentNameInputError? validator(String value) {
    if (value.trim().isEmpty) return ShipmentDocumentNameInputError.required;
    return null;
  }
}
