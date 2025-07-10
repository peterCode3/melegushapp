import 'package:cross_file/cross_file.dart';
import 'package:dio/dio.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import '../services/network/request/logistic.dart';

final class LogisticRepository extends BaseRepository {
  LogisticRepository({required ApiService apiService}) : _apiService = apiService;

  final ApiService _apiService;

  Future<LogisticVehicleList> getVehicles({
    int page = 1,
    int pageSize = 10,
    String? searchQuery,
    int? status,
    int? customer,
    int? destination,
  }) async {
    final responseData = await _apiService.getLogisticVehicles(
      LogisticVehicleListRequest(
        page: page,
        pageSize: pageSize,
        search: searchQuery?.isEmpty ?? true ? null : searchQuery,
        status: status,
        customer: customer,
        destination: destination,
      ),
    );
    return responseData;
  }

  Future<LogisticVehicleData> getVehicleData(int id) async {
    final responseData = await _apiService.getLogisticVehicleData(id);
    return responseData;
  }

  Future<LogisticVehicleFilterData> getVehicleFilterData() async {
    final responseData = await _apiService.getLogisticVehicleFilterData();
    return responseData;
  }

  Future<LogisticVehicleFormData> getVehicleFormData(int? id) async {
    final responseData = await _apiService.getLogisticVehicleFormData(id);
    return responseData;
  }

  Future<LogisticDestinationList> getDestinations({int page = 1, int pageSize = 10, String? searchQuery}) async {
    final responseData = await _apiService.getLogisticDestination(
      LogisticDestinationListRequest(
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
      LogisticDeliveryStatusListRequest(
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
      LogisticPhotoCategoryListRequest(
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
      LogisticInvoiceListRequest(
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

  Future<LogisticVehicleTaskDetail> getVehicleTaskData(int id) async {
    final responseData = await _apiService.getLogisticTaskData(id);
    return responseData;
  }

  Future<LogisticVehicleTaskList> getMyVehicleTasks({int page = 1, int pageSize = 10, String? searchQuery}) async {
    final responseData = await _apiService.getLogisticMyVehicleTasks(
      LogisticVehicleListRequest(
        page: page,
        pageSize: pageSize,
        search: searchQuery?.isEmpty ?? true ? null : searchQuery,
      ),
    );
    return responseData;
  }

  Future<LogisticVehicleTaskDetail> getMyVehicleTaskData(int id) async {
    final responseData = await _apiService.getLogisticMyVehicleTaskData(id);
    return responseData;
  }

  Future<LogisticCustomerInvoiceList> getCustomerInvoice({
    int page = 1,
    int pageSize = 10,
    String? searchQuery,
    List<int>? types,
  }) async {
    final responseData = await _apiService.getLogisticCustomerInvoice(
      LogisticCustomerInvoiceListRequest(
        page: page,
        pageSize: pageSize,
        search: searchQuery?.isEmpty ?? true ? null : searchQuery,
        type: (types?.isEmpty ?? false) ? null : types?.join(','),
      ),
    );
    return responseData;
  }

  Future<LogisticCustomerInvoiceData> getCustomerInvoiceData(int id) async {
    final responseData = await _apiService.getLogisticCustomerInvoiceData(id);
    return responseData;
  }

  Future<LogisticCustomerInvoiceFilterData> getCustomerInvoiceFilterData() async {
    final responseData = await _apiService.getLogisticCustomerInvoiceFilterData();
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
    required String statusType,
  }) async {
    if (icon != null) {
      final attachment = await _apiService.uploadFile('destination_icon', icon);
      iconId = attachment.id;
    }
    final request = CreateUpdateLogisticDeliveryStatusRequest(
      id: id,
      name: name,
      icon: iconId,
      datetime: DateTime.now().toUtc().toIso8601String(),
      statusType: statusType,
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

  Future<PartialLogisticVehicleData> createUpdateVehicle({
    required int? id,
    required String manufacturer,
    required String model,
    required String vin,
    required int? customer,
    required int? destination,
    required VehicleCharacteristics? characteristics,
    required PartialLogisticVehicleTitle? title,
    required bool isKey,
    required bool isHybrid,
    required String? containerNo,
    required List<
      ({
        DateTime date,
        int status,
        int? id,
        DateTime? exportDate,
        DateTime? eta,
        DateTime? loadingDate,
        String? bookingNumber,
      })
    >
    history,
    required List<({int? id, String name, int? fileId, XFile? file})> documents,
    required List<({int? id, int categoryId, int? fileId, XFile? file})> photos,
  }) async {
    final List<Map<String, dynamic>> documentsList = [];
    for (final document in documents) {
      int? fileId = document.fileId;
      if (fileId == null && document.file != null) {
        final attachment = await _apiService.uploadFile('vehicle_document', document.file!);
        fileId = attachment.id;
      }
      if (fileId != null) {
        documentsList.add({if (document.id != null) 'id': document.id, 'name': document.name, 'file': fileId});
      }
    }

    final List<Map<String, dynamic>> photosList = [];
    for (final photo in photos) {
      int? fileId = photo.fileId;
      if (fileId == null && photo.file != null) {
        final attachment = await _apiService.uploadFile('vehicle_photo', photo.file!);
        fileId = attachment.id;
      }
      if (fileId != null) {
        photosList.add({if (photo.id != null) 'id': photo.id, 'category': photo.categoryId, 'file': fileId});
      }
    }

    final List<Map<String, dynamic>> historiesList = [];
    for (final historyItem in history) {
      historiesList.add({
        if (historyItem.id != null) 'id': historyItem.id,
        'datetime': historyItem.date.toLocalString(AppConstants.serverDateTimeFormat),
        'status': historyItem.status,
        'export_date': historyItem.exportDate?.toLocalString(AppConstants.serverDateFormat),
        'eta': historyItem.eta?.toLocalString(AppConstants.serverDateFormat),
        'loading_date': historyItem.loadingDate?.toLocalString(AppConstants.serverDateFormat),
        'booking_number': historyItem.bookingNumber,
      });
    }

    final request = CreateUpdateVehicleRequestData(
      id: id,
      manufacturer: manufacturer,
      model: model,
      vin: vin,
      customer: customer,
      destination: destination,
      characteristics: characteristics,
      title: title,
      isKey: isKey,
      isHybrid: isHybrid,
      containerNo: containerNo,
      photos: photosList,
      history: historiesList,
      documents: documentsList,
    );
    PartialLogisticVehicleData responseData;
    if (id == null) {
      responseData = await _apiService.createLogisticVehicle(request);
    } else {
      responseData = await _apiService.updateLogisticVehicle(id, request);
    }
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

  Future<String> generateInvoicePdf(int id) async {
    final responseData = await _apiService.generateLogisticInvoiceDownloadUrl(id);
    final temporaryDirectory = await getTemporaryDirectory();
    final saveFilePath = path.join(
      temporaryDirectory.path,
      'invoice_${id}_${DateTime.now().microsecondsSinceEpoch.toRadixString(32)}.pdf',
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

  Future<int> getVehiclesCount() {
    return _apiService.getLogisticVehiclesCount();
  }

  Future<int> getInvoicesCount() {
    return _apiService.getLogisticInvoicesCount();
  }

  Future<LogisticVehicleStatusCount> getVehicleStatusCount() {
    return _apiService.getLogisticVehicleStatusCount();
  }

  Future<int> getMyVehicleTasksCount() {
    return _apiService.getLogisticMyVehicleTasksCount();
  }

  Future<LogisticVehicleStatusList> getVehicleStatusList(String type) async {
    final responseData = await _apiService.getLogisticVehicleStatusList(type);
    return responseData;
  }
}
