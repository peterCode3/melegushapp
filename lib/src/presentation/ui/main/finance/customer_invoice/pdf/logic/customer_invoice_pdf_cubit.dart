import 'package:flutter/material.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:share_plus/share_plus.dart';

typedef FinanceCustomerInvoicePdfState = DataState<String>;

final class FinanceCustomerInvoicePdfCubit extends BaseCubit<FinanceCustomerInvoicePdfState> {
  FinanceCustomerInvoicePdfCubit({required this.id, required this.financeRepository})
    : super(const FinanceCustomerInvoicePdfState());

  final int id;
  @protected
  final FinanceRepository financeRepository;

  Future<void> generateInvoicePdf() async {
    final result = await processRequest(
      () => financeRepository.generateInvoicePdf(id),
      loadingHandler: (loading) => emit(state.copyWith(loading: loading)),
      errorHandler: (error, stackTrace) => emit(state.copyWith(error: error)),
    );
    if (result != null) {
      emit(state.copyWith(data: result));
    }
  }

  void sharePdf() {
    final data = state.data;
    if (data == null) return;

    SharePlus.instance.share(ShareParams(files: [XFile(state.data!)]));
  }
}
