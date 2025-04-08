import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/data/model/finance/customer_invoice_model.dart';

import '../services/network/request/finance.dart';

final class FinanceRepository extends BaseRepository {
  FinanceRepository({required ApiService apiService}) : _apiService = apiService;

  final ApiService _apiService;

  Future<FinanceCustomerInvoiceList> getCustomerInvoiceList({int page = 1, int pageSize = 10, String? searchQuery}) async {
    final responseData = await _apiService.getFinanceCustomerInvoiceList(
      FinanceCustomerInvoiceListRequest(
        page: page,
        pageSize: pageSize,
        search: searchQuery?.isEmpty ?? true ? null : searchQuery,
      ),
    );
    return responseData;
  }

  Future<FinanceInvoiceList> getMyInvoiceList({int page = 1, int pageSize = 10, String? searchQuery}) async {
    final responseData = await _apiService.getFinanceMyInvoiceList(
      FinanceMyInvoiceListRequest(
        page: page,
        pageSize: pageSize,
        search: searchQuery?.isEmpty ?? true ? null : searchQuery,
      ),
    );
    return responseData;
  }

  Future<FinanceInvoiceTemplateList> getInvoiceTemplateList({int page = 1, int pageSize = 10, String? searchQuery}) async {
    final responseData = await _apiService.getFinanceInvoiceTemplateList(
      FinanceTemplateListRequest(
        page: page,
        pageSize: pageSize,
        search: searchQuery?.isEmpty ?? true ? null : searchQuery,
      ),
    );
    return responseData;
  }
}
