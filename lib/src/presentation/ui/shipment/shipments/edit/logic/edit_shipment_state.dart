import 'package:cross_file/cross_file.dart';
import 'package:equatable/equatable.dart';
import 'package:formz/formz.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/utils/utils.dart';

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
    this.documents = const [],
  });

  final ShipmentTypeInput typeInput;
  final ShipmentCompanyInput companyInput;
  final ShipmentDateTimeInput dateTimeInput;
  final ShipmentDateTimeInput completeDateTimeInput;
  final bool completed;
  final ProgressStatus<bool> status;
  final DataState<ShipmentFormData> formData;
  final List<LogisticVehicleData> vehicles;
  final List<ShipmentDocumentForm> documents;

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
    documents,
  ];

  @override
  List<FormzInput<Object?, Object?>> get inputs => [
    typeInput,
    companyInput,
    dateTimeInput,
    if (completed) completeDateTimeInput,
  ];

  @override
  bool get isValid => super.isValid && documents.every((element) => element.isValid);

  @override
  bool get isPure => super.isPure && documents.every((element) => element.isPure);

  EditShipmentState copyWith({
    ShipmentTypeInput? typeInput,
    ShipmentCompanyInput? companyInput,
    ShipmentDateTimeInput? dateTimeInput,
    ShipmentDateTimeInput? completeDateTimeInput,
    bool? completed,
    ProgressStatus<bool>? status,
    DataState<ShipmentFormData>? formData,
    List<LogisticVehicleData>? vehicles,
    List<ShipmentDocumentForm>? documents,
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
      documents: documents ?? this.documents,
    );
  }
}

class ShipmentDocumentForm extends Equatable with FormzMixin {
  const ShipmentDocumentForm({
    this.id,
    this.nameInput = const ShipmentDocumentNameInput.pure(),
    this.attachmentFile = const Optional.empty(),
    this.attachment = const Optional.empty(),
  });

  final int? id;
  final ShipmentDocumentNameInput nameInput;
  final Optional<XFile> attachmentFile;
  final Optional<FileAttachment> attachment;

  @override
  List<Object?> get props => [id, nameInput, attachmentFile, attachment];

  @override
  List<FormzInput<Object?, Object?>> get inputs => [nameInput];

  @override
  bool get isValid => super.isValid && (attachmentFile.value != null || attachment.value != null);

  ShipmentDocumentForm copyWith({
    ShipmentDocumentNameInput? nameInput,
    Optional<XFile>? attachmentFile,
    Optional<FileAttachment>? attachment,
  }) {
    return ShipmentDocumentForm(
      id: id,
      nameInput: nameInput ?? this.nameInput,
      attachmentFile: attachmentFile ?? this.attachmentFile,
      attachment: attachment ?? this.attachment,
    );
  }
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
