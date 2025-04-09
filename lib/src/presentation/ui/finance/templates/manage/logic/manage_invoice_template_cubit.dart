import 'package:flutter/foundation.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';

import 'manage_invoice_template_state.dart';

final class ManageFinanceInvoiceTemplateCubit extends BaseCubit<ManageFinanceInvoiceTemplateState> {
  ManageFinanceInvoiceTemplateCubit({
    this.id,
    this.data,
    required LoadingHandler loadingHandler,
    required this.financeRepository,
  }) : _loadingHandler = loadingHandler,
       super(
         ManageFinanceInvoiceTemplateState(
           isEdit: id != null,
           nameInput: data == null ? const TemplateNameInput.pure() : TemplateNameInput.dirty(data.name),
           items:
               data?.items.map((e) {
                 return TemplateItemInputData(id: e.id, itemNameInput: TemplateItemNameInput.dirty(e.description));
               }).toList() ??
               [],
         ),
       );

  final int? id;
  final FinanceInvoiceTemplateData? data;
  final LoadingHandler _loadingHandler;
  @protected
  final FinanceRepository financeRepository;

  void onNameChanged(String value) {
    emit(state.copyWith(nameInput: TemplateNameInput.dirty(value)));
  }

  void onAddItem() {
    final items = [...state.items, const TemplateItemInputData()];
    emit(state.copyWith(items: items));
  }

  void onRemoveItem(int index) {
    final items = [...state.items];
    items.removeAt(index);
    emit(state.copyWith(items: items));
  }

  void onItemNameChanged(int index, String value) {
    final items = [...state.items];
    items[index] = items[index].copyWith(itemNameInput: TemplateItemNameInput.dirty(value));
    emit(state.copyWith(items: items));
  }

  Future<void> save() async {
    if (state.isNotValid) return;

    try {
      emit(state.copyWith(status: const ProgressStatus.processing()));
      final result = await processRequest(
        () => financeRepository.createUpdateInvoiceTemplate(
          id: id,
          name: state.nameInput.value,
          items:
              state.items.map((e) => PartialFinanceTemplateItem(id: e.id, description: e.itemNameInput.value)).toList(),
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
