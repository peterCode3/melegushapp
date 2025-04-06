import 'package:flutter/foundation.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/data/model/logistic/customer_invoice_model.dart';

typedef CustomerInvoiceState = DataState<LogisticCustomerInvoiceData>;

final class CustomerInvoiceDetailCubit extends BaseCubit<CustomerInvoiceState> {
  CustomerInvoiceDetailCubit({
    required this.id,
    required this.logisticRepository,
    LogisticCustomerInvoiceData? customerInvoiceData,
  }) : super(CustomerInvoiceState(data: customerInvoiceData));

  final int id;
  @protected
  final LogisticRepository logisticRepository;

  Future<void> fetch() async {
    final result = await processRequest(
      () => logisticRepository.getCustomerInvoiceData(id),
      loadingHandler: (loading) => emit(state.copyWith(loading: loading)),
      errorHandler: (error, stackTrace) => emit(state.copyWith(error: error)),
    );
    if (result != null) {
      emit(state.copyWith(data: result));
    }
  }
}
