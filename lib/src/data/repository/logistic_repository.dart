import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/data/model/logistic/customer_invoice_model.dart';
import 'package:melegush/src/data/model/logistic/delivery_status_model.dart';
import 'package:melegush/src/data/model/logistic/destination_model.dart';
import 'package:melegush/src/data/model/logistic/invoice_model.dart';
import 'package:melegush/src/data/model/logistic/my_task_model.dart';
import 'package:melegush/src/data/model/logistic/photo_category_model.dart';
import 'package:melegush/src/data/model/logistic/vehicle_task_model.dart';

import '../services/network/request/logistic.dart';

final class LogisticRepository extends BaseRepository {
  LogisticRepository({required ApiService apiService}) : _apiService = apiService;

  final ApiService _apiService;

  Future<LogisticVehicleList> getVehicles({
    int page = 1,
    int pageSize = 10,
    String? searchQuery,
  }) async {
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

  Future<LogisticDestinationList> getDestinations({ int page = 1,
    int pageSize = 10,
    String? searchQuery,}) async {
    final responseData = await _apiService.getLogisticDestination(
      LogisticVehicleListRequest(page: page,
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

  Future<LogisticDeliveryStatusList> getDeliveryStatuses({ int page = 1,
    int pageSize = 10,
    String? searchQuery,}) async {
    final responseData = await _apiService.getLogisticDeliveryStatues(
      LogisticVehicleListRequest(page: page,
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

  Future<LogisticPhotoCategoryList> getPhotoCategories({ int page = 1,
    int pageSize = 10,
    String? searchQuery,}) async {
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

  Future<LogisticInvoiceList> getInvoices({ int page = 1,
    int pageSize = 10,
    String? searchQuery,}) async {
    final responseData = await _apiService.getLogisticInvoices(
      LogisticVehicleListRequest(page: page,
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

  Future<LogisticVehicleTaskList> getVehicleTasks({
    int page = 1,
    int pageSize = 10,
    String? searchQuery,}) async {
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

  Future<LogisticMyVehicleTaskList> getMyVehicleTasks({ int page = 1,
    int pageSize = 10,
    String? searchQuery,}) async {
    final responseData = await _apiService.getLogisticMyVehicleTasks(
      LogisticVehicleListRequest(
        page: page,
        pageSize: pageSize,
        search: searchQuery?.isEmpty ?? true ? null : searchQuery,
      ),);
    return responseData;
  }

  Future<LogisticMyVehicleTaskData> getMyVehicleTaskData(int id) async {
    final responseData = await _apiService.getLogisticMyVehicleTaskData(id);
    return responseData;
  }

  Future<LogisticCustomerInvoiceList> getCustomerInvoice({ int page = 1,
    int pageSize = 10,
    String? searchQuery,}) async {
    final responseData = await _apiService.getLogisticCustomerInvoice(
      LogisticVehicleListRequest(page: page,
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

}
