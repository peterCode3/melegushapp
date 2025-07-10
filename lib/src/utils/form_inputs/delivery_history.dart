import 'package:equatable/equatable.dart';
import 'package:formz/formz.dart';

class DeliveryHistoryForm extends Equatable with FormzMixin {
  const DeliveryHistoryForm({
    this.id,
    this.statusInput = const DeliveryStatusInput.pure(),
    this.dateTimeInput = const DeliveryDateTimeInput.pure(),
    this.exportDateInput = const DeliveryDateInput.pure(),
    this.etaInput = const DeliveryDateInput.pure(),
    this.loadingDateInput = const DeliveryDateInput.pure(),
    this.bookingNumberInput = const DeliveryBookingNumberInput.pure(),
  });

  final int? id;
  final DeliveryStatusInput statusInput;
  final DeliveryDateTimeInput dateTimeInput;
  final DeliveryDateInput exportDateInput;
  final DeliveryDateInput etaInput;
  final DeliveryDateInput loadingDateInput;
  final DeliveryBookingNumberInput bookingNumberInput;

  @override
  List<Object?> get props => [
    id,
    statusInput,
    dateTimeInput,
    exportDateInput,
    etaInput,
    loadingDateInput,
    bookingNumberInput,
  ];

  @override
  List<FormzInput<Object?, Object?>> get inputs => [
    statusInput,
    dateTimeInput,
    exportDateInput,
    etaInput,
    loadingDateInput,
    bookingNumberInput,
  ];

  DeliveryHistoryForm copyWith({
    DeliveryStatusInput? statusInput,
    DeliveryDateTimeInput? dateTimeInput,
    DeliveryDateInput? exportDateInput,
    DeliveryDateInput? etaInput,
    DeliveryDateInput? loadingDateInput,
    DeliveryBookingNumberInput? bookingNumberInput,
  }) {
    return DeliveryHistoryForm(
      id: id,
      statusInput: statusInput ?? this.statusInput,
      dateTimeInput: dateTimeInput ?? this.dateTimeInput,
      exportDateInput: exportDateInput ?? this.exportDateInput,
      etaInput: etaInput ?? this.etaInput,
      loadingDateInput: loadingDateInput ?? this.loadingDateInput,
      bookingNumberInput: bookingNumberInput ?? this.bookingNumberInput,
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

enum DeliveryDateInputError { required }

class DeliveryDateInput extends FormzInput<DateTime?, DeliveryDateInputError> {
  const DeliveryDateInput.pure() : super.pure(null);

  const DeliveryDateInput.dirty(super.value) : super.dirty();

  @override
  DeliveryDateInputError? validator(DateTime? value) {
    // if (value == null) return DeliveryDateInputError.required;
    return null;
  }
}

enum DeliveryBookingNumberInputError { required }

class DeliveryBookingNumberInput extends FormzInput<String, DeliveryBookingNumberInputError> {
  const DeliveryBookingNumberInput.pure() : super.pure('');

  const DeliveryBookingNumberInput.dirty(super.value) : super.dirty();

  @override
  DeliveryBookingNumberInputError? validator(String value) {
    // if (value.trim().isEmpty) return DeliveryBookingNumberInputError.required;
    return null;
  }
}
