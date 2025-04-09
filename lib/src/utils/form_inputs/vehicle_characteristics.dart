import 'package:equatable/equatable.dart';
import 'package:formz/formz.dart';

class VehicleCharacteristicsForm extends Equatable with FormzMixin {
  const VehicleCharacteristicsForm({
    this.manufactureYearInput = const VehicleManufactureYearInput.pure(),
    this.colorInput = const VehicleColorInput.pure(),
    this.lotIdInput = const VehicleLotIdInput.pure(),
    this.buyerIdInput = const VehicleBuyerIdInput.pure(),
  });

  final VehicleManufactureYearInput manufactureYearInput;
  final VehicleColorInput colorInput;
  final VehicleLotIdInput lotIdInput;
  final VehicleBuyerIdInput buyerIdInput;

  @override
  List<Object?> get props => [manufactureYearInput, colorInput, lotIdInput, buyerIdInput];

  @override
  List<FormzInput<Object?, Object?>> get inputs => [manufactureYearInput, colorInput, lotIdInput, buyerIdInput];

  VehicleCharacteristicsForm copyWith({
    VehicleManufactureYearInput? manufactureYearInput,
    VehicleColorInput? colorInput,
    VehicleLotIdInput? lotIdInput,
    VehicleBuyerIdInput? buyerIdInput,
  }) {
    return VehicleCharacteristicsForm(
      manufactureYearInput: manufactureYearInput ?? this.manufactureYearInput,
      colorInput: colorInput ?? this.colorInput,
      lotIdInput: lotIdInput ?? this.lotIdInput,
      buyerIdInput: buyerIdInput ?? this.buyerIdInput,
    );
  }
}

enum VehicleManufactureYearInputError { required, invalid }

class VehicleManufactureYearInput extends FormzInput<String, VehicleManufactureYearInputError> {
  const VehicleManufactureYearInput.pure() : super.pure('');

  const VehicleManufactureYearInput.dirty(super.value) : super.dirty();

  @override
  VehicleManufactureYearInputError? validator(String value) {
    if (value.trim().isEmpty) return VehicleManufactureYearInputError.required;
    final int? year = int.tryParse(value);
    if (year == null) return VehicleManufactureYearInputError.invalid;
    if (year < 1900 || year > DateTime.now().year) return VehicleManufactureYearInputError.invalid;
    return null;
  }
}

enum VehicleColorInputError { required }

class VehicleColorInput extends FormzInput<String, VehicleColorInputError> {
  const VehicleColorInput.pure() : super.pure('');

  const VehicleColorInput.dirty(super.value) : super.dirty();

  @override
  VehicleColorInputError? validator(String value) {
    if (value.trim().isEmpty) return VehicleColorInputError.required;
    return null;
  }
}

enum VehicleLotIdInputError { required }

class VehicleLotIdInput extends FormzInput<String, VehicleLotIdInputError> {
  const VehicleLotIdInput.pure() : super.pure('');

  const VehicleLotIdInput.dirty(super.value) : super.dirty();

  @override
  VehicleLotIdInputError? validator(String value) {
    if (value.trim().isEmpty) return VehicleLotIdInputError.required;
    return null;
  }
}

enum VehicleBuyerIdInputError { required }

class VehicleBuyerIdInput extends FormzInput<String, VehicleBuyerIdInputError> {
  const VehicleBuyerIdInput.pure() : super.pure('');

  const VehicleBuyerIdInput.dirty(super.value) : super.dirty();

  @override
  VehicleBuyerIdInputError? validator(String value) {
    if (value.trim().isEmpty) return VehicleBuyerIdInputError.required;
    return null;
  }
}
