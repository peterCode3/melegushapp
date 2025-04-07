import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/utils/log.dart';

import 'edit_invoice_state.dart';

final class EditLogisticInvoiceCubit extends BaseCubit<EditLogisticInvoiceState> {
  EditLogisticInvoiceCubit({
    required this.id,
    required this.invoiceData,
    required LoadingHandler loadingHandler,
    required this.logisticRepository,
  }) : _loadingHandler = loadingHandler,
       super(
         EditLogisticInvoiceState(
           nameInput:
               invoiceData == null
                   ? const LogisticInvoiceNameInput.pure()
                   : LogisticInvoiceNameInput.dirty(invoiceData.name),
           templateInput:
               invoiceData == null
                   ? const LogisticInvoiceTemplateInput.pure()
                   : LogisticInvoiceTemplateInput.dirty(invoiceData.template),
           dateTimeInput:
               invoiceData == null
                   ? const LogisticInvoiceDateTimeInput.pure()
                   : LogisticInvoiceDateTimeInput.dirty(invoiceData.datetime),
         ),
       ) {
    Timer.run(fetchFormData);
  }

  final int id;
  LogisticInvoiceData? invoiceData;
  final LoadingHandler _loadingHandler;
  @protected
  final LogisticRepository logisticRepository;

  Future<void> fetchFormData() async {
    final result = await processRequest(
      () => logisticRepository.getInvoiceFormData(id),
      loadingHandler: _loadingHandler.handleLoading,
      errorHandler: (error, stackTrace) {
        Log.debug(error);
        Log.debug(stackTrace);
        emit(state.copyWith(formData: state.formData.copyWith(error: error)));
      },
    );

    if (result != null) {
      invoiceData = result.data!;

      emit(
        state.copyWith(
          nameInput: LogisticInvoiceNameInput.dirty(invoiceData!.name),
          templateInput: LogisticInvoiceTemplateInput.dirty(invoiceData!.template),
          dateTimeInput: LogisticInvoiceDateTimeInput.dirty(invoiceData!.datetime),
          consigneeInput:
              invoiceData!.data == null
                  ? const LogisticInvoiceConsigneeInput.pure()
                  : LogisticInvoiceConsigneeInput.dirty(invoiceData!.data?.consignee ?? ''),
          destinationInput:
              invoiceData!.data == null
                  ? const LogisticInvoiceDestinationInput.pure()
                  : LogisticInvoiceDestinationInput.dirty(invoiceData!.data?.destination ?? ''),
          headerInput:
              invoiceData!.data == null
                  ? const LogisticInvoiceHeaderInput.pure()
                  : LogisticInvoiceHeaderInput.dirty(invoiceData!.data?.header ?? ''),
          footerInput:
              invoiceData!.data == null
                  ? const LogisticInvoiceFooterInput.pure()
                  : LogisticInvoiceFooterInput.dirty(invoiceData!.data?.footer ?? ''),
          formData: DataState(data: result),
          vehicles: invoiceData?.vehicles.map((e) => e.vehicle).toList(growable: false),
        ),
      );
    }
  }

  void onNameChanged(String value) {
    emit(state.copyWith(nameInput: LogisticInvoiceNameInput.dirty(value)));
  }

  void onDateTimeChanged(DateTime? value) {
    emit(state.copyWith(dateTimeInput: LogisticInvoiceDateTimeInput.dirty(value)));
  }

  void onConsigneeChanged(String value) {
    emit(state.copyWith(consigneeInput: LogisticInvoiceConsigneeInput.dirty(value)));
  }

  void onDestinationChanged(String value) {
    emit(state.copyWith(destinationInput: LogisticInvoiceDestinationInput.dirty(value)));
  }

  void onHeaderChanged(String value) {
    emit(state.copyWith(headerInput: LogisticInvoiceHeaderInput.dirty(value)));
  }

  void onFooterChanged(String value) {
    emit(state.copyWith(footerInput: LogisticInvoiceFooterInput.dirty(value)));
  }

  void onVehicleAdded(LogisticVehicleData data) {
    final vehicles = [...state.vehicles, data];
    emit(state.copyWith(vehicles: vehicles));
  }

  void onVehicleRemoved(int index) {
    final vehicles = [...state.vehicles];
    vehicles.removeAt(index);
    emit(state.copyWith(vehicles: vehicles));
  }

  Future<void> save() async {
    if (state.isNotValid) return;

    try {
      emit(state.copyWith(status: const ProgressStatus.processing()));
      final result = await processRequest(
        () => logisticRepository.updateInvoice(
          id: id,
          name: state.nameInput.value.trim(),
          template: state.templateInput.value!,
          datetime: state.dateTimeInput.value!.toUtc().toIso8601String(),
          consignee: state.consigneeInput.value,
          destination: state.destinationInput.value,
          header: state.headerInput.value,
          footer: state.footerInput.value,
          vehicles: state.vehicles.map((e) => e.id).toList(growable: false),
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
