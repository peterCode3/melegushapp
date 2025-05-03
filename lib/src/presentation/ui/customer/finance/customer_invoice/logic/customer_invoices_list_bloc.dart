import 'package:flutter/foundation.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/presentation/logic/pagination.dart';

final class FinanceCustomerInvoicesListBloc extends PaginationListBloc<FinanceInvoiceData> {
  FinanceCustomerInvoicesListBloc({required this.financeRepository});

  @protected
  final FinanceRepository financeRepository;

  @override
  Future<PaginationListResult<FinanceInvoiceData>> fetchData({required int page, required String searchQuery}) async {
    final response = await financeRepository.getCustomerInvoiceList(page: page, pageSize: 20, searchQuery: searchQuery);
    return PaginationListResult(results: response.results, page: response.page);
  }
}
