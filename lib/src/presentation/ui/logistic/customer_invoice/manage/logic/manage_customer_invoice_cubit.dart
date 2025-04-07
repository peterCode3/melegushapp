import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/data/model/logistic/customer_invoice_model.dart';

import 'manage_customer_invoice_state.dart';

final class ManageLogisticCustomerInvoiceCubit extends BaseCubit<ManageLogisticCustomerInvoiceState> {
  ManageLogisticCustomerInvoiceCubit({
    this.invoiceId,
    this.invoiceData,
    required LoadingHandler loadingHandler,
    required this.logisticRepository,
  }) : _loadingHandler = loadingHandler,

       super(
         ManageLogisticCustomerInvoiceState(
           isEdit: invoiceId != null,
           typeInput:
               invoiceData == null
                   ? const LogisticCustomerInvoiceTypeInput.pure()
                   : LogisticCustomerInvoiceTypeInput.dirty(invoiceData.type.id),
           dateInput: invoiceData == null ? const InvoiceDateInput.pure() : InvoiceDateInput.dirty(invoiceData.date),
           attachment: Optional(invoiceData?.file),
         ),
       );

  final int? invoiceId;
  final LogisticCustomerInvoiceData? invoiceData;
  final LoadingHandler _loadingHandler;
  @protected
  final LogisticRepository logisticRepository;

  Future<void> fetchFormData() async {
    final result = await processRequest(
      () => logisticRepository.getCustomerInvoiceFormData(invoiceId),
      loadingHandler: (loading) => emit(state.copyWith(formData: state.formData.copyWith(loading: loading))),
      errorHandler: (error, stackTrace) => emit(state.copyWith(formData: state.formData.copyWith(error: error))),
    );
    if (result != null) {
      emit(state.copyWith(formData: DataState(data: result)));
    }
  }

  void onTypeChanged(int value) {
    emit(state.copyWith(typeInput: LogisticCustomerInvoiceTypeInput.dirty(value)));
  }

  void onDateChanged(DateTime value) {
    emit(state.copyWith(dateInput: InvoiceDateInput.dirty(value)));
  }

  Future<void> onSelectAttachment() async {
    final result = await FilePicker.platform.pickFiles(
      withData: true,
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
    );
    if (result != null && result.files.isNotEmpty) {
      emit(state.copyWith(attachmentFile: Optional(result.files.first.xFile)));
    }
  }

  void onRemoveAttachment() {
    emit(state.copyWith(attachmentFile: const Optional.empty(), attachment: const Optional.empty()));
  }

  Future<void> save() async {
    if (state.isNotValid || (state.attachmentFile.value == null && state.attachment.value == null)) return;

    try {
      emit(state.copyWith(status: const ProgressStatus.processing()));
      final result = await processRequest(
        () => logisticRepository.createUpdateCustomerInvoice(
          id: invoiceId,
          type: state.typeInput.value!,
          date: state.dateInput.value!,
          file: state.attachmentFile.value,
          fileId: state.attachment.value?.id,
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
