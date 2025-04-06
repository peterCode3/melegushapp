import 'package:flutter/foundation.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/data/model/logistic/invoice_model.dart';

typedef InvoiceDetailState = DataState<LogisticInvoiceData>;

final class InvoiceDetailCubit extends BaseCubit<InvoiceDetailState> {
  InvoiceDetailCubit({required this.id, required this.logisticRepository, LogisticInvoiceData? invoiceData})
    : super(InvoiceDetailState(data: invoiceData));

  final int id;
  @protected
  final LogisticRepository logisticRepository;

  Future<void> fetch() async {
    final result = await processRequest(
      () => logisticRepository.getInvoiceData(id),
      loadingHandler: (loading) => emit(state.copyWith(loading: loading)),
      errorHandler: (error, stackTrace) => emit(state.copyWith(error: error)),
    );
    if (result != null) {
      emit(state.copyWith(data: result));
    }
  }
}
