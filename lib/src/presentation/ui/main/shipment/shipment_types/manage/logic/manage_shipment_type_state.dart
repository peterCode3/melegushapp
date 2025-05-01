import 'package:cross_file/cross_file.dart';
import 'package:equatable/equatable.dart';
import 'package:formz/formz.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';

class ManageShipmentTypeState extends Equatable with FormzMixin {
  const ManageShipmentTypeState({
    required this.isEdit,
    this.englishNameInput = const ShipmentTypeNameInput.pure(),
    this.russianNameInput = const ShipmentTypeNameInput.pure(),
    this.initialStatusInput = const ShipmentTypeStatusInput.pure(),
    this.completeStatusInput = const ShipmentTypeStatusInput.pure(),
    this.iconFile = const Optional.empty(),
    this.icon = const Optional.empty(),
    this.status = const ProgressStatus.initial(),
    this.formData = const DataState(),
  });

  final bool isEdit;
  final ShipmentTypeNameInput englishNameInput;
  final ShipmentTypeNameInput russianNameInput;
  final ShipmentTypeStatusInput initialStatusInput;
  final ShipmentTypeStatusInput completeStatusInput;
  final Optional<XFile> iconFile;
  final Optional<FileAttachment> icon;
  final ProgressStatus<ShipmentTypeData> status;
  final DataState<ShipmentTypeFormData> formData;

  @override
  List<Object?> get props => [
    isEdit,
    englishNameInput,
    russianNameInput,
    initialStatusInput,
    completeStatusInput,
    iconFile,
    icon,
    status,
    formData,
  ];

  @override
  List<FormzInput<Object?, Object?>> get inputs => [
    englishNameInput,
    russianNameInput,
    initialStatusInput,
    completeStatusInput,
  ];

  ManageShipmentTypeState copyWith({
    ShipmentTypeNameInput? englishNameInput,
    ShipmentTypeNameInput? russianNameInput,
    ShipmentTypeStatusInput? initialStatusInput,
    ShipmentTypeStatusInput? completeStatusInput,
    Optional<XFile>? iconFile,
    Optional<FileAttachment>? icon,
    ProgressStatus<ShipmentTypeData>? status,
    DataState<ShipmentTypeFormData>? formData,
  }) {
    return ManageShipmentTypeState(
      isEdit: isEdit,
      englishNameInput: englishNameInput ?? this.englishNameInput,
      russianNameInput: russianNameInput ?? this.russianNameInput,
      initialStatusInput: initialStatusInput ?? this.initialStatusInput,
      completeStatusInput: completeStatusInput ?? this.completeStatusInput,
      iconFile: iconFile ?? this.iconFile,
      icon: icon ?? this.icon,
      status: status ?? this.status,
      formData: formData ?? this.formData,
    );
  }
}

enum ShipmentTypeNameInputError { required }

class ShipmentTypeNameInput extends FormzInput<String, ShipmentTypeNameInputError> {
  const ShipmentTypeNameInput.pure() : super.pure('');

  const ShipmentTypeNameInput.dirty(super.value) : super.dirty();

  @override
  ShipmentTypeNameInputError? validator(String value) {
    if (value.trim().isEmpty) return ShipmentTypeNameInputError.required;
    return null;
  }
}

class ShipmentTypeStatusInput extends FormzInput<int?, Null> {
  const ShipmentTypeStatusInput.pure() : super.pure(null);

  const ShipmentTypeStatusInput.dirty(super.value) : super.dirty();

  @override
  Null validator(int? value) {
    return null;
  }
}
