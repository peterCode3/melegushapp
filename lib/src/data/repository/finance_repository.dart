import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';

import '../services/network/request/finance.dart';

final class FinanceRepository extends BaseRepository {
  FinanceRepository({required ApiService apiService}) : _apiService = apiService;

  final ApiService _apiService;

  Future<FinanceInvoiceList> getCustomerInvoiceList({int page = 1, int pageSize = 10, String? searchQuery}) async {
    final responseData = await _apiService.getFinanceCustomerInvoiceList(
      FinanceCustomerInvoiceListRequest(
        page: page,
        pageSize: pageSize,
        search: searchQuery?.isEmpty ?? true ? null : searchQuery,
      ),
    );
    return responseData;
  }

  Future<void> deleteFinanceCustomerInvoice(int id) async {
    await _apiService.deleteFinanceCustomerInvoice(id);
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

  Future<FinanceInvoiceTemplateList> getInvoiceTemplateList({
    int page = 1,
    int pageSize = 10,
    String? searchQuery,
  }) async {
    final responseData = await _apiService.getFinanceInvoiceTemplateList(
      FinanceTemplateListRequest(
        page: page,
        pageSize: pageSize,
        search: searchQuery?.isEmpty ?? true ? null : searchQuery,
      ),
    );
    return responseData;
  }

  Future<void> deleteFinanceInvoiceTemplate(int id) async {
    await _apiService.deleteFinanceInvoiceTemplate(id);
  }

  Future<FinanceInvoiceTemplateData> createUpdateInvoiceTemplate({
    int? id,
    required String name,
    required List<PartialFinanceTemplateItem> items,
  }) async {
    final request = CreateUpdateInvoiceTemplateRequestData(
      id: id,
      name: name,
      items: items,
      datetime: DateTime.now().toUtc().toIso8601String(),
    );
    FinanceInvoiceTemplateData responseData;
    if (id == null) {
      responseData = await _apiService.createFinanceInvoiceTemplate(request);
    } else {
      responseData = await _apiService.updateFinanceInvoiceTemplate(id, request);
    }
    return responseData;
  }
}
