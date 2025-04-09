import 'package:cross_file/cross_file.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/utils/utils.dart';

import '../services/network/request/logistic.dart';

final class LogisticRepository extends BaseRepository {
  LogisticRepository({required ApiService apiService}) : _apiService = apiService;

  final ApiService _apiService;

  Future<LogisticVehicleList> getVehicles({int page = 1, int pageSize = 10, String? searchQuery}) async {
    final responseData = await _apiService.getLogisticVehicles(
      LogisticVehicleListRequest(
        page: page,
        pageSize: pageSize,
        search: searchQuery?.isEmpty ?? true ? null : searchQuery,
      ),
    );
    return responseData;
  }

  Future<LogisticVehicleData> getVehicleData(int id) async {
    final responseData = await _apiService.getLogisticVehicleData(id);
    return responseData;
  }

  Future<LogisticDestinationList> getDestinations({int page = 1, int pageSize = 10, String? searchQuery}) async {
    final responseData = await _apiService.getLogisticDestination(
      LogisticVehicleListRequest(
        page: page,
        pageSize: pageSize,
        search: searchQuery?.isEmpty ?? true ? null : searchQuery,
      ),
    );
    return responseData;
  }

  Future<LogisticDestinationData> getDestinationData(int id) async {
    final responseData = await _apiService.getLogisticDestinationData(id);
    return responseData;
  }

  Future<LogisticDeliveryStatusList> getDeliveryStatuses({int page = 1, int pageSize = 10, String? searchQuery}) async {
    final responseData = await _apiService.getLogisticDeliveryStatues(
      LogisticVehicleListRequest(
        page: page,
        pageSize: pageSize,
        search: searchQuery?.isEmpty ?? true ? null : searchQuery,
      ),
    );
    return responseData;
  }

  Future<LogisticDeliveryStatusData> getDeliveryStatusData(int id) async {
    final responseData = await _apiService.getLogisticDeliveryStatusData(id);
    return responseData;
  }

  Future<LogisticPhotoCategoryList> getPhotoCategories({int page = 1, int pageSize = 10, String? searchQuery}) async {
    final responseData = await _apiService.getLogisticPhotoCategories(
      LogisticVehicleListRequest(
        page: page,
        pageSize: pageSize,
        search: searchQuery?.isEmpty ?? true ? null : searchQuery,
      ),
    );
    return responseData;
  }

  Future<LogisticPhotoCategoryData> getPhotoCategoriesData(int id) async {
    final responseData = await _apiService.getLogisticPhotoCategoriesData(id);
    return responseData;
  }

  Future<LogisticInvoiceList> getInvoices({int page = 1, int pageSize = 10, String? searchQuery}) async {
    final responseData = await _apiService.getLogisticInvoices(
      LogisticVehicleListRequest(
        page: page,
        pageSize: pageSize,
        search: searchQuery?.isEmpty ?? true ? null : searchQuery,
      ),
    );
    return responseData;
  }

  Future<LogisticInvoiceData> getInvoiceData(int id) async {
    final responseData = await _apiService.getLogisticInvoiceData(id);
    return responseData;
  }

  Future<LogisticVehicleTaskList> getVehicleTasks({int page = 1, int pageSize = 10, String? searchQuery}) async {
    final responseData = await _apiService.getLogisticTasks(
      LogisticVehicleListRequest(
        page: page,
        pageSize: pageSize,
        search: searchQuery?.isEmpty ?? true ? null : searchQuery,
      ),
    );
    return responseData;
  }

  Future<LogisticVehicleTaskData> getVehicleTaskData(int id) async {
    final responseData = await _apiService.getLogisticTaskData(id);
    return responseData;
  }

  Future<LogisticMyVehicleTaskList> getMyVehicleTasks({int page = 1, int pageSize = 10, String? searchQuery}) async {
    final responseData = await _apiService.getLogisticMyVehicleTasks(
      LogisticVehicleListRequest(
        page: page,
        pageSize: pageSize,
        search: searchQuery?.isEmpty ?? true ? null : searchQuery,
      ),
    );
    return responseData;
  }

  Future<LogisticMyVehicleTaskData> getMyVehicleTaskData(int id) async {
    final responseData = await _apiService.getLogisticMyVehicleTaskData(id);
    return responseData;
  }

  Future<LogisticCustomerInvoiceList> getCustomerInvoice({int page = 1, int pageSize = 10, String? searchQuery}) async {
    final responseData = await _apiService.getLogisticCustomerInvoice(
      LogisticVehicleListRequest(
        page: page,
        pageSize: pageSize,
        search: searchQuery?.isEmpty ?? true ? null : searchQuery,
      ),
    );
    return responseData;
  }

  Future<LogisticCustomerInvoiceData> getCustomerInvoiceData(int id) async {
    final responseData = await _apiService.getLogisticCustomerInvoiceData(id);
    return responseData;
  }

  Future<LogisticCustomerInvoiceFormData> getCustomerInvoiceFormData(int? invoiceId) async {
    final responseData = await _apiService.getLogisticCustomerInvoiceFormData(invoiceId);
    return responseData;
  }

  Future<LogisticInvoiceFormData> getInvoiceFormData(int? invoiceId) async {
    final responseData = await _apiService.getLogisticInvoiceFormData(invoiceId);
    return responseData;
  }

  Future<LogisticCustomerInvoiceData> createUpdateCustomerInvoice({
    int? id,
    required int type,
    required DateTime date,
    required int? fileId,
    required XFile? file,
  }) async {
    if (file != null) {
      final attachment = await _apiService.uploadFile('pricing', file);
      fileId = attachment.id;
    }
    final request = CreateUpdateLogisticCustomerInvoiceRequest(
      id: id,
      type: type,
      date: date.toLocalString(AppConstants.serverDateFormat),
      file: fileId!,
    );
    LogisticCustomerInvoiceData responseData;
    if (id == null) {
      responseData = await _apiService.createLogisticCustomerInvoice(request);
    } else {
      responseData = await _apiService.updateLogisticCustomerInvoice(id, request);
    }
    return responseData;
  }

  Future<LogisticPhotoCategoryData> createUpdatePhotoCategory({int? id, required LocalizedValue name}) async {
    final request = CreateUpdateLogisticPhotoCategoryRequest(id: id, name: name);
    LogisticPhotoCategoryData responseData;
    if (id == null) {
      responseData = await _apiService.createLogisticPhotoCategory(request);
    } else {
      responseData = await _apiService.updateLogisticPhotoCategory(id, request);
    }
    return responseData;
  }

  Future<LogisticDeliveryStatusData> createUpdateDeliveryStatus({
    int? id,
    required LocalizedValue name,
    required int? iconId,
    required XFile? icon,
  }) async {
    if (icon != null) {
      final attachment = await _apiService.uploadFile('destination_icon', icon);
      iconId = attachment.id;
    }
    final request = CreateUpdateLogisticDeliveryStatusRequest(
      id: id,
      name: name,
      icon: iconId!,
      datetime: DateTime.now().toUtc().toIso8601String(),
    );
    LogisticDeliveryStatusData responseData;
    if (id == null) {
      responseData = await _apiService.createLogisticDeliveryStatus(request);
    } else {
      responseData = await _apiService.updateLogisticDeliveryStatus(id, request);
    }
    return responseData;
  }

  Future<LogisticDestinationData> createUpdateDestination({
    int? id,
    required LocalizedValue country,
    required LocalizedValue city,
    required int? iconId,
    required XFile? icon,
  }) async {
    if (icon != null) {
      final attachment = await _apiService.uploadFile('destination_icon', icon);
      iconId = attachment.id;
    }
    final request = CreateUpdateLogisticDestinationRequest(
      id: id,
      country: country,
      city: city,
      icon: iconId!,
      datetime: DateTime.now().toUtc().toIso8601String(),
    );
    LogisticDestinationData responseData;
    if (id == null) {
      responseData = await _apiService.createLogisticDestination(request);
    } else {
      responseData = await _apiService.updateLogisticDestination(id, request);
    }
    return responseData;
  }

  Future<LogisticInvoiceData> createInvoice({required String name, required String template}) async {
    final responseData = await _apiService.createLogisticInvoice(
      CreateLogisticInvoiceRequest(name: name, template: template, datetime: DateTime.now().toUtc().toIso8601String()),
    );
    return responseData;
  }

  Future<bool> updateInvoice({
    required int id,
    required String name,
    required String template,
    required String datetime,
    required String consignee,
    required String destination,
    required String header,
    required String footer,
    required List<int> vehicles,
  }) async {
    await _apiService.updateLogisticInvoice(
      id,
      UpdateLogisticInvoiceRequest(
        id: id,
        name: name,
        template: template,
        datetime: datetime,
        data: LogisticInvoiceDetails(consignee: consignee, destination: destination, header: header, footer: footer),
        vehicles: vehicles.map((e) => VehicleInfo(vehicle: e)).toList(growable: false),
      ),
    );
    return true;
  }

  Future<List<LogisticVehicleData>> searchVehicles(int invoiceId, String vin) async {
    final responseData = await _apiService.searchLogisticVehicles(invoiceId, vin);
    return responseData;
  }

  Future<void> deleteVehicle(int id) async {
    await _apiService.deleteLogisticVehicle(id);
  }

  Future<void> deleteDestination(int id) async {
    await _apiService.deleteLogisticDestination(id);
  }

  Future<void> deleteDeliveryStatus(int id) async {
    await _apiService.deleteLogisticDeliveryStatus(id);
  }

  Future<void> deletePhotoCategory(int id) async {
    await _apiService.deleteLogisticPhotoCategory(id);
  }

  Future<void> deleteInvoice(int id) async {
    await _apiService.deleteLogisticInvoice(id);
  }

  Future<void> deleteCustomerInvoice(int id) async {
    await _apiService.deleteLogisticCustomerInvoice(id);
  }
}
