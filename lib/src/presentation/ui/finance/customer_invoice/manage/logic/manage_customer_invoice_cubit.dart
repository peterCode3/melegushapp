import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/utils/utils.dart';

import 'manage_customer_invoice_state.dart';

final class ManageFinanceCustomerInvoiceCubit extends BaseCubit<ManageFinanceCustomerInvoiceState> {
  ManageFinanceCustomerInvoiceCubit({
    required this.id,
    required this.invoiceData,
    required LoadingHandler loadingHandler,
    required this.financeRepository,
  }) : _loadingHandler = loadingHandler,
       super(
         ManageFinanceCustomerInvoiceState(
           isEdit: id != null,
           nameInput: invoiceData == null ? const InvoiceNameInput.pure() : InvoiceNameInput.dirty(invoiceData.name),
           dateTimeInput:
               invoiceData == null
                   ? const InvoiceDateTimeInput.pure()
                   : InvoiceDateTimeInput.dirty(invoiceData.datetime),
         ),
       ) {
    Timer.run(fetchFormData);
  }

  final int? id;
  FinanceInvoiceData? invoiceData;
  final LoadingHandler _loadingHandler;
  @protected
  final FinanceRepository financeRepository;

  Future<void> fetchFormData() async {
    final result = await processRequest(
      () => financeRepository.getCustomerInvoiceFormData(id),
      loadingHandler: _loadingHandler.handleLoading,
      errorHandler: (error, stackTrace) => emit(state.copyWith(formData: state.formData.copyWith(error: error))),
    );

    if (result != null) {
      ManageFinanceCustomerInvoiceState updatedState = state.copyWith(formData: DataState(data: result));

      if (result.data != null) {
        final invoiceData = result.data!;
        updatedState = updatedState.copyWith(
          nameInput: InvoiceNameInput.dirty(invoiceData.name),
          dateTimeInput: InvoiceDateTimeInput.dirty(invoiceData.datetime),
          customerInput: InvoiceCustomerInput.dirty(invoiceData.customer),
          headerInput: invoiceData.data == null ? null : InvoiceHeaderInput.dirty(invoiceData.data?.header ?? ''),
          footerInput: invoiceData.data == null ? null : InvoiceFooterInput.dirty(invoiceData.data?.footer ?? ''),
          details: invoiceData.items
              .map(
                (e) => InvoiceDetailsInputData(
                  id: e.id,
                  descriptionInput: InvoiceDescriptionInput.dirty(e.description ?? ''),
                  priceInput: InvoicePriceInput.dirty(e.amountInDefault.toString()),
                ),
              )
              .toList(growable: false),

          payments: invoiceData.payments
              .map(
                (e) => InvoicePaymentsInputData(
                  id: e.id,
                  descriptionInput: InvoiceDescriptionInput.dirty(e.description ?? ''),
                  dateTimeInput: InvoiceDateTimeInput.dirty(e.datetime),
                  priceInput: InvoicePriceInput.dirty(e.amountInDefault.toString()),
                ),
              )
              .toList(growable: false),
        );
      }

      emit(updatedState);
    }
  }

  void onNameChanged(String value) {
    emit(state.copyWith(nameInput: InvoiceNameInput.dirty(value)));
  }

  void onCustomerChanged(int? value) {
    emit(state.copyWith(customerInput: InvoiceCustomerInput.dirty(value)));
  }

  void onDateTimeChanged(DateTime? value) {
    emit(state.copyWith(dateTimeInput: InvoiceDateTimeInput.dirty(value)));
  }

  void onHeaderChanged(String value) {
    emit(state.copyWith(headerInput: InvoiceHeaderInput.dirty(value)));
  }

  void onFooterChanged(String value) {
    emit(state.copyWith(footerInput: InvoiceFooterInput.dirty(value)));
  }

  void addDetails() {
    emit(state.copyWith(details: [...state.details, const InvoiceDetailsInputData()]));
  }

  void removeDetails(int index) {
    final details = [...state.details];
    details.removeAt(index);
    emit(state.copyWith(details: details));
  }

  void onDetailsTemplateApplied(int templateId) {
    final template = state.formData.data?.detailTemplates.where((element) => element.id == templateId).firstOrNull;
    if (template != null) {
      final details = List.generate(template.items.length, (index) {
        return InvoiceDetailsInputData(
          descriptionInput: InvoiceDescriptionInput.dirty(template.items[index].description),
        );
      });

      emit(state.copyWith(details: details));
    }
  }

  void onDetailsDescriptionChanged(int index, String value) {
    final details = [...state.details];
    details[index] = details[index].copyWith(descriptionInput: InvoiceDescriptionInput.dirty(value));
    emit(state.copyWith(details: details));
  }

  void onDetailsPriceChanged(int index, String value) {
    final details = [...state.details];
    details[index] = details[index].copyWith(priceInput: InvoicePriceInput.dirty(value));
    emit(state.copyWith(details: details));
  }

  void addPayments() {
    emit(
      state.copyWith(
        payments: [
          ...state.payments,
          InvoicePaymentsInputData(dateTimeInput: InvoiceDateTimeInput.dirty(DateTime.now())),
        ],
      ),
    );
  }

  void removePayments(int index) {
    final payments = [...state.payments];
    payments.removeAt(index);
    emit(state.copyWith(payments: payments));
  }

  void onPaymentsTemplateApplied(int templateId) {
    final template = state.formData.data?.detailTemplates.where((element) => element.id == templateId).firstOrNull;
    if (template != null) {
      final payments = List.generate(template.items.length, (index) {
        return InvoicePaymentsInputData(
          descriptionInput: InvoiceDescriptionInput.dirty(template.items[index].description),
          dateTimeInput: InvoiceDateTimeInput.dirty(DateTime.now()),
        );
      });

      emit(state.copyWith(payments: payments));
    }
  }

  void onPaymentsDescriptionChanged(int index, String value) {
    final payments = [...state.payments];
    payments[index] = payments[index].copyWith(descriptionInput: InvoiceDescriptionInput.dirty(value));
    emit(state.copyWith(payments: payments));
  }

  void onPaymentsDateTimeChanged(int index, DateTime? value) {
    final payments = [...state.payments];
    payments[index] = payments[index].copyWith(dateTimeInput: InvoiceDateTimeInput.dirty(value));
    emit(state.copyWith(payments: payments));
  }

  void onPaymentsPriceChanged(int index, String value) {
    final payments = [...state.payments];
    payments[index] = payments[index].copyWith(priceInput: InvoicePriceInput.dirty(value));
    emit(state.copyWith(payments: payments));
  }

  Future<void> save() async {
    if (state.isNotValid) return;

    try {
      emit(state.copyWith(status: const ProgressStatus.processing()));
      final result = await processRequest(
        () => financeRepository.createUpdateCustomerInvoice(
          id: id,
          name: state.nameInput.value.trim(),
          customer: state.customerInput.value!,
          template: state.formData.data?.data?.template,
          datetime: state.dateTimeInput.value!,
          data: FinanceInvoiceExtraData(footer: state.footerInput.value, header: state.headerInput.value),
          items: state.details
              .map((element) {
                return PartialFinanceInvoiceItem(
                  id: element.id,
                  invoice: id,
                  description: element.descriptionInput.value,
                  amountInCurrency: element.priceInput.value.toDouble(),
                  amountInDefault: element.priceInput.value.toDouble(),
                  currency: state.formData.data!.primaryCurrency.code,
                  exchangeRate: 1,
                );
              })
              .toList(growable: false),
          payments: state.payments
              .map((element) {
                return PartialFinanceInvoiceItem(
                  id: element.id,
                  invoice: id,
                  description: element.descriptionInput.value,
                  datetime: element.dateTimeInput.value!,
                  amountInCurrency: element.priceInput.value.toDouble(),
                  amountInDefault: element.priceInput.value.toDouble(),
                  currency: state.formData.data!.primaryCurrency.code,
                  exchangeRate: 1,
                );
              })
              .toList(growable: false),
        ),
        loadingHandler: _loadingHandler.handleLoading,
        throwOnError: true,
      );
      if (result != null) {
        emit(state.copyWith(status: ProgressStatus.success(result)));
      }
    } catch (error, stackTrace) {
      emit(state.copyWith(status: ProgressStatus.failed(error)));
      handleError(error, stackTrace);
    }
  }
}
