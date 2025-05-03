import 'package:flutter/foundation.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/presentation/logic/pagination.dart';

final class FinanceMyInvoicesListBloc extends PaginationListBloc<FinanceInvoiceData> {
  FinanceMyInvoicesListBloc({required this.financeRepository});

  @protected
  final FinanceRepository financeRepository;

  @override
  Future<PaginationListResult<FinanceInvoiceData>> fetchData({required int page, required String searchQuery}) async {
    final response = await financeRepository.getMyInvoiceList(page: page, pageSize: 20, searchQuery: searchQuery);
    return PaginationListResult(results: response.results, page: response.page);
  }
}
