import 'package:equatable/equatable.dart';
import 'package:formz/formz.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/utils/utils.dart';

class ManageFinanceCustomerInvoiceState extends Equatable with FormzMixin {
  const ManageFinanceCustomerInvoiceState({
    required this.isEdit,
    this.nameInput = const InvoiceNameInput.pure(),
    this.customerInput = const InvoiceCustomerInput.pure(),
    this.dateTimeInput = const InvoiceDateTimeInput.pure(),
    this.headerInput = const InvoiceHeaderInput.pure(),
    this.footerInput = const InvoiceFooterInput.pure(),
    this.status = const ProgressStatus.initial(),
    this.formData = const DataState(),
    this.details = const [],
    this.payments = const [],
  });

  final bool isEdit;
  final InvoiceNameInput nameInput;
  final InvoiceCustomerInput customerInput;
  final InvoiceDateTimeInput dateTimeInput;
  final InvoiceHeaderInput headerInput;
  final InvoiceFooterInput footerInput;
  final ProgressStatus<bool> status;
  final DataState<FinanceInvoiceFormData> formData;
  final List<InvoiceDetailsInputData> details;
  final List<InvoicePaymentsInputData> payments;

  @override
  List<Object?> get props => [
    isEdit,
    nameInput,
    customerInput,
    dateTimeInput,
    headerInput,
    footerInput,
    status,
    formData,
    details,
    payments,
  ];

  @override
  List<FormzInput<Object?, Object?>> get inputs => [nameInput, dateTimeInput, headerInput, footerInput];

  @override
  bool get isPure =>
      super.isPure && details.every((element) => element.isPure) && details.every((element) => element.isPure);

  @override
  bool get isValid =>
      super.isValid && details.every((element) => element.isValid) && details.every((element) => element.isValid);

  ManageFinanceCustomerInvoiceState copyWith({
    InvoiceNameInput? nameInput,
    InvoiceCustomerInput? customerInput,
    InvoiceDateTimeInput? dateTimeInput,
    InvoiceHeaderInput? headerInput,
    InvoiceFooterInput? footerInput,
    ProgressStatus<bool>? status,
    DataState<FinanceInvoiceFormData>? formData,
    List<InvoiceDetailsInputData>? details,
    List<InvoicePaymentsInputData>? payments,
  }) {
    return ManageFinanceCustomerInvoiceState(
      isEdit: isEdit,
      nameInput: nameInput ?? this.nameInput,
      customerInput: customerInput ?? this.customerInput,
      dateTimeInput: dateTimeInput ?? this.dateTimeInput,
      headerInput: headerInput ?? this.headerInput,
      footerInput: footerInput ?? this.footerInput,
      status: status ?? this.status,
      formData: formData ?? this.formData,
      details: details ?? this.details,
      payments: payments ?? this.payments,
    );
  }
}

class InvoiceDetailsInputData extends Equatable with FormzMixin {
  const InvoiceDetailsInputData({
    this.id,
    this.descriptionInput = const InvoiceDescriptionInput.pure(),
    this.priceInput = const InvoicePriceInput.pure(),
  });

  final int? id;
  final InvoiceDescriptionInput descriptionInput;
  final InvoicePriceInput priceInput;

  @override
  List<Object?> get props => [id, descriptionInput, priceInput];

  @override
  List<FormzInput<Object?, Object?>> get inputs => [descriptionInput, priceInput];

  InvoiceDetailsInputData copyWith({
    int? id,
    InvoiceDescriptionInput? descriptionInput,
    InvoicePriceInput? priceInput,
  }) {
    return InvoiceDetailsInputData(
      id: id ?? this.id,
      descriptionInput: descriptionInput ?? this.descriptionInput,
      priceInput: priceInput ?? this.priceInput,
    );
  }
}

class InvoicePaymentsInputData extends Equatable with FormzMixin {
  const InvoicePaymentsInputData({
    this.id,
    this.descriptionInput = const InvoiceDescriptionInput.pure(),
    this.dateTimeInput = const InvoiceDateTimeInput.pure(),
    this.priceInput = const InvoicePriceInput.pure(),
  });

  final int? id;
  final InvoiceDescriptionInput descriptionInput;
  final InvoiceDateTimeInput dateTimeInput;
  final InvoicePriceInput priceInput;

  @override
  List<Object?> get props => [id, descriptionInput, dateTimeInput, priceInput];

  @override
  List<FormzInput<Object?, Object?>> get inputs => [descriptionInput, dateTimeInput, priceInput];

  InvoicePaymentsInputData copyWith({
    int? id,
    InvoiceDescriptionInput? descriptionInput,
    InvoiceDateTimeInput? dateTimeInput,
    InvoicePriceInput? priceInput,
  }) {
    return InvoicePaymentsInputData(
      id: id ?? this.id,
      descriptionInput: descriptionInput ?? this.descriptionInput,
      dateTimeInput: dateTimeInput ?? this.dateTimeInput,
      priceInput: priceInput ?? this.priceInput,
    );
  }
}
