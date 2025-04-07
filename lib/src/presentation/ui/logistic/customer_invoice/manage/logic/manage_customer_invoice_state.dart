import 'package:cross_file/cross_file.dart';
import 'package:equatable/equatable.dart';
import 'package:formz/formz.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/data/model/logistic/customer_invoice_model.dart';

class ManageLogisticCustomerInvoiceState extends Equatable with FormzMixin {
  const ManageLogisticCustomerInvoiceState({
    required this.isEdit,
    this.typeInput = const LogisticCustomerInvoiceTypeInput.pure(),
    this.dateInput = const InvoiceDateInput.pure(),
    this.attachmentFile = const Optional.empty(),
    this.attachment = const Optional.empty(),
    this.status = const ProgressStatus.initial(),
    this.formData = const DataState(),
  });

  final bool isEdit;
  final LogisticCustomerInvoiceTypeInput typeInput;
  final InvoiceDateInput dateInput;
  final Optional<XFile> attachmentFile;
  final Optional<FileAttachment> attachment;
  final ProgressStatus<LogisticCustomerInvoiceData> status;
  final DataState<LogisticCustomerInvoiceFormData> formData;

  @override
  List<Object?> get props => [isEdit, typeInput, dateInput, attachmentFile, attachment, status, formData];

  @override
  List<FormzInput<Object?, Object?>> get inputs => [typeInput, dateInput];

  ManageLogisticCustomerInvoiceState copyWith({
    LogisticCustomerInvoiceTypeInput? typeInput,
    InvoiceDateInput? dateInput,
    Optional<XFile>? attachmentFile,
    Optional<FileAttachment>? attachment,
    ProgressStatus<LogisticCustomerInvoiceData>? status,
    DataState<LogisticCustomerInvoiceFormData>? formData,
  }) {
    return ManageLogisticCustomerInvoiceState(
      isEdit: isEdit,
      typeInput: typeInput ?? this.typeInput,
      dateInput: dateInput ?? this.dateInput,
      attachmentFile: attachmentFile ?? this.attachmentFile,
      attachment: attachment ?? this.attachment,
      status: status ?? this.status,
      formData: formData ?? this.formData,
    );
  }
}

enum LogisticCustomerInvoiceTypeInputError { required }

class LogisticCustomerInvoiceTypeInput extends FormzInput<int?, LogisticCustomerInvoiceTypeInputError> {
  const LogisticCustomerInvoiceTypeInput.pure() : super.pure(null);

  const LogisticCustomerInvoiceTypeInput.dirty(super.value) : super.dirty();

  @override
  LogisticCustomerInvoiceTypeInputError? validator(int? value) {
    if (value == null) return LogisticCustomerInvoiceTypeInputError.required;
    return null;
  }
}

enum InvoiceDateInputError { required }

class InvoiceDateInput extends FormzInput<DateTime?, InvoiceDateInputError> {
  const InvoiceDateInput.pure() : super.pure(null);

  const InvoiceDateInput.dirty(super.value) : super.dirty();

  @override
  InvoiceDateInputError? validator(DateTime? value) {
    if (value == null) return InvoiceDateInputError.required;
    return null;
  }
}
