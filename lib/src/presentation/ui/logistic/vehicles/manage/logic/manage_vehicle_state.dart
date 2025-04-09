import 'package:equatable/equatable.dart';
import 'package:formz/formz.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/utils/utils.dart';

class ManageLogisticVehicleState extends Equatable with FormzMixin {
  const ManageLogisticVehicleState({
    required this.isEdit,
    this.status = const ProgressStatus.initial(),
    this.documents = const [],
  });

  final bool isEdit;
  final ProgressStatus<bool> status;
  final List<DocumentForm> documents;

  @override
  List<Object?> get props => [isEdit, status, documents];

  @override
  List<FormzInput<Object, Object?>> get inputs => [];

  ManageLogisticVehicleState copyWith({ProgressStatus<bool>? status, List<DocumentForm>? documents}) {
    return ManageLogisticVehicleState(
      isEdit: isEdit,
      status: status ?? this.status,
      documents: documents ?? this.documents,
    );
  }
}
