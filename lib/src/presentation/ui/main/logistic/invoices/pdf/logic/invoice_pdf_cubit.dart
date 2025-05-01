import 'package:flutter/material.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:share_plus/share_plus.dart';

typedef LogisticInvoicePdfState = DataState<String>;

final class LogisticInvoicePdfCubit extends BaseCubit<LogisticInvoicePdfState> {
  LogisticInvoicePdfCubit({required this.id, required this.logisticRepository})
    : super(const LogisticInvoicePdfState());

  final int id;
  @protected
  final LogisticRepository logisticRepository;

  Future<void> generateInvoicePdf() async {
    final result = await processRequest(
      () => logisticRepository.generateInvoicePdf(id),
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
