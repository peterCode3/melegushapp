import 'package:flutter/foundation.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/presentation/logic/pagination.dart';

final class LogisticCustomerInvoiceListBloc extends PaginationListBloc<LogisticCustomerInvoiceData> {
  LogisticCustomerInvoiceListBloc({required this.logisticRepository});

  @protected
  final LogisticRepository logisticRepository;

  @override
  Future<PaginationListResult<LogisticCustomerInvoiceData>> fetchData({
    required int page,
    required String searchQuery,
  }) async {
    final response = await logisticRepository.getCustomerInvoice(page: page, pageSize: 20, searchQuery: searchQuery);
    return PaginationListResult(results: response.results, page: response.page);
  }
}
