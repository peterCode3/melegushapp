import 'package:formz/formz.dart';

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
