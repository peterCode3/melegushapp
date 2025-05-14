import 'package:dio/dio.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import '../services/network/request/finance.dart';

final class FinanceRepository extends BaseRepository {
  FinanceRepository({required ApiService apiService}) : _apiService = apiService;

  final ApiService _apiService;

  Future<FinanceInvoiceList> getCustomerInvoiceList({
    int page = 1,
    int pageSize = 10,
    String? searchQuery,
    List<InvoiceStatus>? status,
    List<int>? customers,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final responseData = await _apiService.getFinanceCustomerInvoiceList(
      FinanceCustomerInvoiceListRequest(
        page: page,
        pageSize: pageSize,
        search: searchQuery?.isEmpty ?? true ? null : searchQuery,
        status: (status?.isEmpty ?? false) ? null : status?.map((e) => e.value).join(','),
        customer: (customers?.isEmpty ?? false) ? null : customers?.join(','),
        dateEnd: endDate,
        dateStart: startDate,
      ),
    );
    return responseData;
  }

  Future<FinanceInvoiceFormData> getCustomerInvoiceFormData(int? id) async {
    final responseData = await _apiService.getFinanceCustomerInvoiceFormData(id);
    return responseData;
  }

  Future<void> deleteFinanceCustomerInvoice(int id) async {
    await _apiService.deleteFinanceCustomerInvoice(id);
  }

  Future<FinanceInvoiceList> getMyInvoiceList({
    int page = 1,
    int pageSize = 10,
    String? searchQuery,
    List<InvoiceStatus>? status,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final responseData = await _apiService.getFinanceMyInvoiceList(
      FinanceMyInvoiceListRequest(
        page: page,
        pageSize: pageSize,
        search: searchQuery?.isEmpty ?? true ? null : searchQuery,
        status: (status?.isEmpty ?? false) ? null : status?.map((e) => e.value).join(','),
        dateEnd: endDate,
        dateStart: startDate,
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

  Future<bool> createUpdateCustomerInvoice({
    required int? id,
    required String name,
    required int customer,
    required DateTime datetime,
    required String? template,
    required FinanceInvoiceExtraData? data,
    required List<PartialFinanceInvoiceItem>? items,
    required List<PartialFinanceInvoiceItem>? payments,
  }) async {
    final request = CreateUpdateFinanceInvoiceRequestData(
      id: id,
      name: name,
      customer: customer,
      datetime: datetime.toUtc().toIso8601String(),
      template: template,
      data: data,
      items: items,
      payments: payments,
    );
    if (id == null) {
      await _apiService.createFinanceCustomerInvoice(request);
    } else {
      await _apiService.updateFinanceCustomerInvoice(id, request);
    }
    return true;
  }

  Future<FinanceInvoiceFilterData> getCustomerInvoiceFilter() async {
    final responseData = await _apiService.getFinanceCustomerInvoiceFilter();
    return responseData;
  }

  Future<String> generateInvoicePdf(int id) async {
    final responseData = await _apiService.generateFinanceInvoiceDownloadUrl(id);
    final temporaryDirectory = await getTemporaryDirectory();
    final saveFilePath = path.join(
      temporaryDirectory.path,
      'invoice_${id}_${DateTime.now().microsecondsSinceEpoch.toRadixString(32).toUpperCase()}.pdf',
    );
    final dioClient = Dio();
    await dioClient.download(
      responseData.file,
      saveFilePath,
      options: Options(
        receiveTimeout: const Duration(minutes: 5),
        sendTimeout: const Duration(minutes: 5),
        responseType: ResponseType.bytes,
      ),
    );
    dioClient.close();
    return saveFilePath;
  }

  Future<InvoicesStatusCounts> getCustomerInvoicesCount() async {
    final responseData = await _apiService.getFinanceCustomerInvoicesCount();
    return responseData.statusCounts;
  }

  Future<CustomerFinanceInvoiceList> getStatusWiseInvoiceList(
    InvoiceStatus status, {
    int page = 1,
    int pageSize = 10,
    String? searchQuery,
  }) async {
    final responseData = await _apiService.getFinanceStatusWiseInvoiceList(
      FinanceStatusWiseInvoiceListRequest(
        page: page,
        pageSize: pageSize,
        status: status,
        search: searchQuery?.isEmpty ?? true ? null : searchQuery,
      ),
    );
    return responseData;
  }
}
