import 'package:equatable/equatable.dart';
import 'package:formz/formz.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/utils/utils.dart';

class CreateShipmentState extends Equatable with FormzMixin {
  const CreateShipmentState({
    this.typeInput = const ShipmentTypeInput.pure(),
    this.status = const ProgressStatus.initial(),
    this.formData = const DataState(),
  });

  final ShipmentTypeInput typeInput;
  final ProgressStatus<PartialShipmentData> status;
  final DataState<ShipmentFormData> formData;

  @override
  List<Object?> get props => [typeInput, status, formData];

  @override
  List<FormzInput<Object?, Object?>> get inputs => [typeInput];

  CreateShipmentState copyWith({
    ShipmentTypeInput? typeInput,
    ProgressStatus<PartialShipmentData>? status,
    DataState<ShipmentFormData>? formData,
  }) {
    return CreateShipmentState(
      typeInput: typeInput ?? this.typeInput,
      status: status ?? this.status,
      formData: formData ?? this.formData,
    );
  }
}
