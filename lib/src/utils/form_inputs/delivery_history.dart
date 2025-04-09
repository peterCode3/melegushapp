import 'package:equatable/equatable.dart';
import 'package:formz/formz.dart';

class DeliveryHistoryForm extends Equatable with FormzMixin {
  const DeliveryHistoryForm({
    this.id,
    this.statusInput = const DeliveryStatusInput.pure(),
    this.dateTimeInput = const DeliveryDateTimeInput.pure(),
  });

  final int? id;
  final DeliveryStatusInput statusInput;
  final DeliveryDateTimeInput dateTimeInput;

  @override
  List<Object?> get props => [id, statusInput, dateTimeInput];

  @override
  List<FormzInput<Object?, Object?>> get inputs => [statusInput, dateTimeInput];

  DeliveryHistoryForm copyWith({DeliveryStatusInput? statusInput, DeliveryDateTimeInput? dateTimeInput}) {
    return DeliveryHistoryForm(
      id: id,
      statusInput: statusInput ?? this.statusInput,
      dateTimeInput: dateTimeInput ?? this.dateTimeInput,
    );
  }
}

enum DeliveryStatusInputError { required }

class DeliveryStatusInput extends FormzInput<int?, DeliveryStatusInputError> {
  const DeliveryStatusInput.pure() : super.pure(null);

  const DeliveryStatusInput.dirty(super.value) : super.dirty();

  @override
  DeliveryStatusInputError? validator(int? value) {
    if (value == null) return DeliveryStatusInputError.required;
    return null;
  }
}

enum DeliveryDateTimeInputError { required }

class DeliveryDateTimeInput extends FormzInput<DateTime?, DeliveryDateTimeInputError> {
  const DeliveryDateTimeInput.pure() : super.pure(null);

  const DeliveryDateTimeInput.dirty(super.value) : super.dirty();

  @override
  DeliveryDateTimeInputError? validator(DateTime? value) {
    if (value == null) return DeliveryDateTimeInputError.required;
    return null;
  }
}
