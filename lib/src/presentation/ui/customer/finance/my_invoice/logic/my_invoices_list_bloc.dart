import 'package:flutter/foundation.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/presentation/logic/pagination.dart';

final class FinanceMyInvoicesListBloc extends PaginationListBloc<PartialFinanceInvoiceData> {
  FinanceMyInvoicesListBloc({required this.status, required this.financeRepository});

  final InvoiceStatus status;

  @protected
  final FinanceRepository financeRepository;

  @override
  Future<PaginationListResult<PartialFinanceInvoiceData>> fetchData({
    required int page,
    required String searchQuery,
  }) async {
    final response = await financeRepository.getStatusWiseInvoiceList(status);
    return PaginationListResult(results: response.results?.invoices ?? [], page: response.page);
  }
}
