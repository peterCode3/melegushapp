import 'package:equatable/equatable.dart';
import 'package:formz/formz.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/utils/utils.dart';

class CreateLogisticInvoiceState extends Equatable with FormzMixin {
  const CreateLogisticInvoiceState({
    this.nameInput = const InvoiceNameInput.pure(),
    this.templateInput = const InvoiceTemplateInput.pure(),
    this.status = const ProgressStatus.initial(),
    this.formData = const DataState(),
  });

  final InvoiceNameInput nameInput;
  final InvoiceTemplateInput templateInput;
  final ProgressStatus<LogisticInvoiceData> status;
  final DataState<LogisticInvoiceFormData> formData;

  @override
  List<Object?> get props => [nameInput, templateInput, status, formData];

  @override
  List<FormzInput<Object?, Object?>> get inputs => [nameInput, templateInput];

  CreateLogisticInvoiceState copyWith({
    InvoiceNameInput? nameInput,
    InvoiceTemplateInput? templateInput,
    ProgressStatus<LogisticInvoiceData>? status,
    DataState<LogisticInvoiceFormData>? formData,
  }) {
    return CreateLogisticInvoiceState(
      nameInput: nameInput ?? this.nameInput,
      templateInput: templateInput ?? this.templateInput,
      status: status ?? this.status,
      formData: formData ?? this.formData,
    );
  }
}
