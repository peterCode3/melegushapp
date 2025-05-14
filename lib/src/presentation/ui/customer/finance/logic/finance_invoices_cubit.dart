import 'package:flutter/foundation.dart';
import 'package:melegush/src/core/base/base_cubit.dart';
import 'package:melegush/src/core/base/base_state.dart';
import 'package:melegush/src/data/data.dart';

typedef FinanceInvoicesState = DataState<InvoicesStatusCounts>;

final class FinanceInvoicesCubit extends BaseCubit<FinanceInvoicesState> {
  FinanceInvoicesCubit({required this.financeRepository}) : super(const DataState(data: InvoicesStatusCounts()));

  @protected
  final FinanceRepository financeRepository;

  Future<void> fetchData() async {
    final result = await processRequest(
      financeRepository.getCustomerInvoicesCount,
      loadingHandler: (loading) => emit(state.copyWith(loading: loading)),
      errorHandler: (error, stackTrace) => emit(state.copyWith(error: error)),
    );
    if (result != null) {
      emit(state.copyWith(data: result));
    }
  }
}
