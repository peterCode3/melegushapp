import 'package:cross_file/cross_file.dart';
import 'package:equatable/equatable.dart';
import 'package:formz/formz.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';

class ManageShipmentCompanyState extends Equatable with FormzMixin {
  const ManageShipmentCompanyState({
    required this.isEdit,
    this.nameInput = const ShipmentCompanyNameInput.pure(),
    this.typeInput = const ShipmentTypeInput.pure(),
    this.iconFile = const Optional.empty(),
    this.icon = const Optional.empty(),
    this.status = const ProgressStatus.initial(),
    this.formData = const DataState(),
  });

  final bool isEdit;
  final ShipmentCompanyNameInput nameInput;
  final ShipmentTypeInput typeInput;
  final Optional<XFile> iconFile;
  final Optional<FileAttachment> icon;
  final ProgressStatus<ShipmentCompanyData> status;
  final DataState<ShipmentCompanyFormData> formData;

  @override
  List<Object?> get props => [isEdit, nameInput, typeInput, iconFile, icon, status, formData];

  @override
  List<FormzInput<Object?, Object?>> get inputs => [nameInput, typeInput];

  ManageShipmentCompanyState copyWith({
    ShipmentCompanyNameInput? nameInput,
    ShipmentTypeInput? typeInput,
    Optional<XFile>? iconFile,
    Optional<FileAttachment>? icon,
    ProgressStatus<ShipmentCompanyData>? status,
    DataState<ShipmentCompanyFormData>? formData,
  }) {
    return ManageShipmentCompanyState(
      isEdit: isEdit,
      nameInput: nameInput ?? this.nameInput,
      typeInput: typeInput ?? this.typeInput,
      iconFile: iconFile ?? this.iconFile,
      icon: icon ?? this.icon,
      status: status ?? this.status,
      formData: formData ?? this.formData,
    );
  }
}

enum ShipmentCompanyNameInputError { required }

class ShipmentCompanyNameInput extends FormzInput<String, ShipmentCompanyNameInputError> {
  const ShipmentCompanyNameInput.pure() : super.pure('');

  const ShipmentCompanyNameInput.dirty(super.value) : super.dirty();

  @override
  ShipmentCompanyNameInputError? validator(String value) {
    if (value.trim().isEmpty) return ShipmentCompanyNameInputError.required;
    return null;
  }
}

enum ShipmentTypeInputError { required }

class ShipmentTypeInput extends FormzInput<List<ShipmentTypeData>, ShipmentTypeInputError> {
  const ShipmentTypeInput.pure() : super.pure(const []);

  const ShipmentTypeInput.dirty(super.value) : super.dirty();

  @override
  ShipmentTypeInputError? validator(List<ShipmentTypeData> value) {
    if (value.isEmpty) return ShipmentTypeInputError.required;
    return null;
  }
}
