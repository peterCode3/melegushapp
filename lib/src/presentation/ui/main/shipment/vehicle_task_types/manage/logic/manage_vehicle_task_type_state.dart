import 'package:cross_file/cross_file.dart';
import 'package:equatable/equatable.dart';
import 'package:formz/formz.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';

class ManageShipmentVehicleTaskTypeState extends Equatable with FormzMixin {
  const ManageShipmentVehicleTaskTypeState({
    required this.isEdit,
    this.englishNameInput = const ShipmentVehicleTaskTypeNameInput.pure(),
    this.russianNameInput = const ShipmentVehicleTaskTypeNameInput.pure(),
    this.assignedToInput = const ShipmentVehicleTaskAssignedToInput.pure(),
    this.iconFile = const Optional.empty(),
    this.icon = const Optional.empty(),
    this.status = const ProgressStatus.initial(),
    this.formData = const DataState(),
  });

  final bool isEdit;
  final ShipmentVehicleTaskTypeNameInput englishNameInput;
  final ShipmentVehicleTaskTypeNameInput russianNameInput;
  final ShipmentVehicleTaskAssignedToInput assignedToInput;
  final Optional<XFile> iconFile;
  final Optional<FileAttachment> icon;
  final ProgressStatus<VehicleTaskTypeData> status;
  final DataState<VehicleTaskTypeFormData> formData;

  @override
  List<Object?> get props => [isEdit, englishNameInput, russianNameInput, assignedToInput, iconFile, icon, status, formData];

  @override
  List<FormzInput<Object?, Object?>> get inputs => [englishNameInput, russianNameInput, assignedToInput];

  ManageShipmentVehicleTaskTypeState copyWith({
    ShipmentVehicleTaskTypeNameInput? englishNameInput,
    ShipmentVehicleTaskTypeNameInput? russianNameInput,
    ShipmentVehicleTaskAssignedToInput? assignedToInput,
    Optional<XFile>? iconFile,
    Optional<FileAttachment>? icon,
    ProgressStatus<VehicleTaskTypeData>? status,
    DataState<VehicleTaskTypeFormData>? formData,
  }) {
    return ManageShipmentVehicleTaskTypeState(
      isEdit: isEdit,
      englishNameInput: englishNameInput ?? this.englishNameInput,
      russianNameInput: russianNameInput ?? this.russianNameInput,
      assignedToInput: assignedToInput ?? this.assignedToInput,
      iconFile: iconFile ?? this.iconFile,
      icon: icon ?? this.icon,
      status: status ?? this.status,
      formData: formData ?? this.formData,
    );
  }
}

enum ShipmentVehicleTaskTypeNameInputError { required }

class ShipmentVehicleTaskTypeNameInput extends FormzInput<String, ShipmentVehicleTaskTypeNameInputError> {
  const ShipmentVehicleTaskTypeNameInput.pure() : super.pure('');

  const ShipmentVehicleTaskTypeNameInput.dirty(super.value) : super.dirty();

  @override
  ShipmentVehicleTaskTypeNameInputError? validator(String value) {
    if (value.trim().isEmpty) return ShipmentVehicleTaskTypeNameInputError.required;
    return null;
  }
}

enum ShipmentVehicleTaskAssignedToInputError { required }

class ShipmentVehicleTaskAssignedToInput
    extends FormzInput<List<CustomerData>, ShipmentVehicleTaskAssignedToInputError> {
  const ShipmentVehicleTaskAssignedToInput.pure() : super.pure(const []);

  const ShipmentVehicleTaskAssignedToInput.dirty(super.value) : super.dirty();

  @override
  ShipmentVehicleTaskAssignedToInputError? validator(List<CustomerData> value) {
    if (value.isEmpty) return ShipmentVehicleTaskAssignedToInputError.required;
    return null;
  }
}
