import 'package:equatable/equatable.dart';
import 'package:formz/formz.dart';

class VehicleTitleForm extends Equatable with FormzMixin {
  const VehicleTitleForm({
    this.titleInput = const VehicleTitleInput.pure(),
    this.typeInput = const VehicleTitleTypeInput.pure(),
    this.dateInput = const VehicleTitleDateInput.pure(),
    this.numberInput = const VehicleTitleNumberInput.pure(),
    this.stateInput = const VehicleTitleStateInput.pure(),
    this.amountInput = const VehicleTitleAmountInput.pure(),
  });

  final VehicleTitleInput titleInput;
  final VehicleTitleTypeInput typeInput;
  final VehicleTitleDateInput dateInput;
  final VehicleTitleNumberInput numberInput;
  final VehicleTitleStateInput stateInput;
  final VehicleTitleAmountInput amountInput;

  @override
  List<Object?> get props => [titleInput, typeInput, dateInput, numberInput, stateInput, amountInput];

  @override
  List<FormzInput<Object?, Object?>> get inputs => [
    titleInput,
    typeInput,
    dateInput,
    numberInput,
    stateInput,
    amountInput,
  ];

  VehicleTitleForm copyWith({
    VehicleTitleInput? titleInput,
    VehicleTitleDateInput? dateInput,
    VehicleTitleTypeInput? typeInput,
    VehicleTitleNumberInput? numberInput,
    VehicleTitleStateInput? stateInput,
    VehicleTitleAmountInput? amountInput,
  }) {
    return VehicleTitleForm(
      titleInput: titleInput ?? this.titleInput,
      typeInput: typeInput ?? this.typeInput,
      dateInput: dateInput ?? this.dateInput,
      numberInput: numberInput ?? this.numberInput,
      stateInput: stateInput ?? this.stateInput,
      amountInput: amountInput ?? this.amountInput,
    );
  }
}

class VehicleTitleInput extends FormzInput<bool, Null> {
  const VehicleTitleInput.pure() : super.pure(true);

  const VehicleTitleInput.dirty(super.value) : super.dirty();

  @override
  Null validator(bool value) {}
}

class VehicleTitleTypeInput extends FormzInput<String?, Null> {
  const VehicleTitleTypeInput.pure() : super.pure(null);

  const VehicleTitleTypeInput.dirty(super.value) : super.dirty();

  @override
  Null validator(String? value) {
    return null;
  }
}

enum VehicleTitleDateInputError { required }

class VehicleTitleDateInput extends FormzInput<DateTime?, Null> {
  const VehicleTitleDateInput.pure() : super.pure(null);

  const VehicleTitleDateInput.dirty(super.value) : super.dirty();

  @override
  Null validator(DateTime? value) {
    return null;
  }
}

class VehicleTitleNumberInput extends FormzInput<String, Null> {
  const VehicleTitleNumberInput.pure() : super.pure('');

  const VehicleTitleNumberInput.dirty(super.value) : super.dirty();

  @override
  Null validator(String value) {
    return null;
  }
}

class VehicleTitleStateInput extends FormzInput<String, Null> {
  const VehicleTitleStateInput.pure() : super.pure('');

  const VehicleTitleStateInput.dirty(super.value) : super.dirty();

  @override
  Null validator(String value) => null;
}

class VehicleTitleAmountInput extends FormzInput<String, Null> {
  const VehicleTitleAmountInput.pure() : super.pure('');

  const VehicleTitleAmountInput.dirty(super.value) : super.dirty();

  @override
  Null validator(String value) {
    return null;
  }
}
