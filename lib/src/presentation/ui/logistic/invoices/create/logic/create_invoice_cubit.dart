import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/data/model/logistic/customer_invoice_model.dart';

import 'create_invoice_state.dart';

final class CreateLogisticInvoiceCubit extends BaseCubit<CreateLogisticInvoiceState> {
  CreateLogisticInvoiceCubit({required LoadingHandler loadingHandler, required this.logisticRepository})
    : _loadingHandler = loadingHandler,
      super(const CreateLogisticInvoiceState());

  final LoadingHandler _loadingHandler;
  @protected
  final LogisticRepository logisticRepository;

  Future<void> fetchFormData() async {
    final result = await processRequest(
      () => logisticRepository.getInvoiceFormData(null),
      loadingHandler: (loading) => emit(state.copyWith(formData: state.formData.copyWith(loading: loading))),
      errorHandler: (error, stackTrace) => emit(state.copyWith(formData: state.formData.copyWith(error: error))),
    );
    if (result != null) {
      emit(state.copyWith(formData: DataState(data: result)));
    }
  }

  void onNameChanged(String value) {
    emit(state.copyWith(nameInput: LogisticInvoiceNameInput.dirty(value)));
  }

  void onTemplateChanged(String? value) {
    emit(state.copyWith(templateInput: LogisticInvoiceTemplateInput.dirty(value)));
  }

  Future<void> save() async {
    if (state.isNotValid) return;

    try {
      emit(state.copyWith(status: const ProgressStatus.processing()));
      final result = await processRequest(
        () => logisticRepository.createInvoice(
          name: state.nameInput.value.trim(),
          template: state.templateInput.value!,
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
