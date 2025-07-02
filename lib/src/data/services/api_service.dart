import 'dart:async';
import 'dart:convert';

import 'package:cross_file/cross_file.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:http_parser/http_parser.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/utils/log.dart';
import 'package:mime/mime.dart' as mime;

import 'network/request/auth.dart';
import 'network/request/finance.dart';
import 'network/request/logistic.dart';
import 'network/request/shipment.dart';
import 'network/request/user.dart';
import 'network/response/auth.dart';

List<T> _parseList<T>(dynamic value, T Function(Map<String, dynamic> json) parser) {
  if (value is String && value.isNotEmpty) {
    try {
      value = jsonDecode(value);
    } catch (error) {
      Log.error('_parseList => $error');
    }
  }
  if (value is! Iterable) return [];

  final List<T> list = <T>[];
  for (final element in value) {
    try {
      list.add(parser(element as Map<String, dynamic>));
    } catch (error, stackTrace) {
      Log.error('_parseList => $error');
      Log.error('_parseList => $stackTrace');
    }
  }
  return list;
}

class ApiService {
  ApiService(this._dioClient);

  final Dio _dioClient;

  FutureOr<T> _parseResponseData<T>(Response<dynamic> response, T Function(dynamic responseData) parser) {
    return compute((message) {
      try {
        return parser(message);
      } catch (error, stackTrace) {
        Log.error('_parseResponseData => $error');
        Log.error('_parseResponseData => $stackTrace');
        rethrow;
      }
    }, response.data);
  }

  //region ---------------------------------------- Auth ----------------------------------------

  Future<AuthSuccessResponse> userLogin(LoginRequest request) async {
    final response = await _dioClient.post<dynamic>('/v1/user/login/', data: request.toJson());
    return _parseResponseData(
      response,
      (responseData) => AuthSuccessResponse.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<UserProfileData> getUserProfile() async {
    final response = await _dioClient.get<dynamic>('/v1/user/account/');
    return _parseResponseData(
      response,
      (responseData) => UserProfileData.fromJson(responseData['user'] as Map<String, dynamic>),
    );
  }

  Future<void> changePassword(ChangePasswordRequest request) async {
    await _dioClient.post<dynamic>('/v1/user/user/change-password/', data: request.toJson());
  }

  Future<void> updateProfile(UpdateProfileRequest request) async {
    await _dioClient.post<dynamic>('/v1/user/user/change-profile/', data: request.toJson());
  }

  Future<DashboardData> getDashboardData() async {
    final response = await _dioClient.get<dynamic>('/v1/logistic/dashboard/');
    return _parseResponseData(response, (responseData) => DashboardData.fromJson(responseData as Map<String, dynamic>));
  }

  //endregion ---------------------------------------- Auth ----------------------------------------

  //region ---------------------------------------- Dashboard ----------------------------------------
  Future<DashboardData> getDashboard() async {
    final response = await _dioClient.get<dynamic>('/v1/logistic/dashboard');
    return _parseResponseData(response, (responseData) => DashboardData.fromJson(responseData as Map<String, dynamic>));
  }

  //endregion ---------------------------------------- Dashboard ----------------------------------------

  //region ---------------------------------------- Logistic ----------------------------------------
  Future<LogisticVehicleList> getLogisticVehicles(LogisticVehicleListRequest request) async {
    final response = await _dioClient.get<dynamic>('/v1/logistic/vehicle/', queryParameters: request.toJson());
    return _parseResponseData(
      response,
      (responseData) => LogisticVehicleList.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<LogisticVehicleData> getLogisticVehicleData(int id) async {
    final response = await _dioClient.get<dynamic>('/v1/logistic/vehicle/$id');
    return _parseResponseData(
      response,
      (responseData) => LogisticVehicleData.fromJson(responseData as Map<String, dynamic>),
    );
  }

  // filter data
  Future<LogisticVehicleFilterData> getLogisticVehicleFilterData() async {
    final response = await _dioClient.get<dynamic>('/v1/logistic/vehicle/filter-data/');
    return _parseResponseData(
      response,
      (responseData) => LogisticVehicleFilterData.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<LogisticVehicleFormData> getLogisticVehicleFormData(int? id) async {
    final response = await _dioClient.get<dynamic>(
      id == null ? '/v1/logistic/vehicle/form-data/' : '/v1/logistic/vehicle/$id/form-data/',
    );
    return _parseResponseData(
      response,
      (responseData) => LogisticVehicleFormData.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<PartialLogisticVehicleData> createLogisticVehicle(CreateUpdateVehicleRequestData request) async {
    final response = await _dioClient.post<dynamic>('/v1/logistic/vehicle/', data: request.toJson());
    return _parseResponseData(
      response,
      (responseData) => PartialLogisticVehicleData.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<PartialLogisticVehicleData> updateLogisticVehicle(int id, CreateUpdateVehicleRequestData request) async {
    final response = await _dioClient.put<dynamic>('/v1/logistic/vehicle/$id/', data: request.toJson());
    return _parseResponseData(
      response,
      (responseData) => PartialLogisticVehicleData.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<void> deleteLogisticVehicle(int id) async {
    await _dioClient.delete<dynamic>('/v1/logistic/vehicle/$id/');
  }

  Future<LogisticDestinationList> getLogisticDestination(LogisticDestinationListRequest request) async {
    final response = await _dioClient.get<dynamic>('/v1/logistic/destination/', queryParameters: request.toJson());
    return _parseResponseData(
      response,
      (responseData) => LogisticDestinationList.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<LogisticDestinationData> getLogisticDestinationData(int id) async {
    final response = await _dioClient.get<dynamic>('/v1/logistic/destination/$id');
    return _parseResponseData(
      response,
      (responseData) => LogisticDestinationData.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<void> deleteLogisticDestination(int id) async {
    await _dioClient.delete<dynamic>('/v1/logistic/destination/$id/');
  }

  Future<LogisticDeliveryStatusList> getLogisticDeliveryStatues(LogisticDeliveryStatusListRequest request) async {
    final response = await _dioClient.get<dynamic>('/v1/logistic/delivery-status/', queryParameters: request.toJson());
    return _parseResponseData(
      response,
      (responseData) => LogisticDeliveryStatusList.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<LogisticDeliveryStatusData> getLogisticDeliveryStatusData(int id) async {
    final response = await _dioClient.get<dynamic>('/v1/logistic/delivery-status/$id');
    return _parseResponseData(
      response,
      (responseData) => LogisticDeliveryStatusData.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<void> deleteLogisticDeliveryStatus(int id) async {
    await _dioClient.delete<dynamic>('/v1/logistic/delivery-status/$id/');
  }

  Future<LogisticPhotoCategoryList> getLogisticPhotoCategories(LogisticPhotoCategoryListRequest request) async {
    final response = await _dioClient.get<dynamic>(
      '/v1/logistic/vehicle-photo-category',
      queryParameters: request.toJson(),
    );
    return _parseResponseData(
      response,
      (responseData) => LogisticPhotoCategoryList.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<LogisticPhotoCategoryData> getLogisticPhotoCategoriesData(int id) async {
    final response = await _dioClient.get<dynamic>('/v1/logistic/vehicle-photo-category/$id');
    return _parseResponseData(
      response,
      (responseData) => LogisticPhotoCategoryData.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<void> deleteLogisticPhotoCategory(int id) async {
    await _dioClient.delete<dynamic>('/v1/logistic/vehicle-photo-category/$id/');
  }

  Future<LogisticInvoiceList> getLogisticInvoices(LogisticInvoiceListRequest request) async {
    final response = await _dioClient.get<dynamic>('/v1/logistic/invoice', queryParameters: request.toJson());
    return _parseResponseData(
      response,
      (responseData) => LogisticInvoiceList.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<LogisticInvoiceData> getLogisticInvoiceData(int id) async {
    final response = await _dioClient.get<dynamic>('/v1/logistic/invoice/$id');
    return _parseResponseData(
      response,
      (responseData) => LogisticInvoiceData.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<void> deleteLogisticInvoice(int id) async {
    await _dioClient.delete<dynamic>('/v1/logistic/invoice/$id/');
  }

  Future<LogisticVehicleTaskList> getLogisticTasks(LogisticVehicleListRequest request) async {
    final response = await _dioClient.get<dynamic>('/v1/logistic/vehicle-task/', queryParameters: request.toJson());
    return _parseResponseData(
      response,
      (responseData) => LogisticVehicleTaskList.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<LogisticVehicleTaskDetail> getLogisticTaskData(int id) async {
    final response = await _dioClient.get<dynamic>('/v1/logistic/vehicle-task/$id');
    return _parseResponseData(
      response,
      (responseData) => LogisticVehicleTaskDetail.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<LogisticVehicleTaskList> getLogisticMyVehicleTasks(LogisticVehicleListRequest request) async {
    final response = await _dioClient.get<dynamic>('/v1/logistic/vehicle-task/my/', queryParameters: request.toJson());
    return _parseResponseData(
      response,
      (responseData) => LogisticVehicleTaskList.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<LogisticVehicleTaskDetail> getLogisticMyVehicleTaskData(int id) async {
    final response = await _dioClient.get<dynamic>('/v1/logistic/vehicle-task/my/$id');
    return _parseResponseData(
      response,
      (responseData) => LogisticVehicleTaskDetail.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<LogisticCustomerInvoiceList> getLogisticCustomerInvoice(LogisticCustomerInvoiceListRequest request) async {
    final response = await _dioClient.get<dynamic>('/v1/logistic/pricing', queryParameters: request.toJson());
    return _parseResponseData(
      response,
      (responseData) => LogisticCustomerInvoiceList.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<LogisticCustomerInvoiceData> getLogisticCustomerInvoiceData(int id) async {
    final response = await _dioClient.get<dynamic>('/v1/logistic/pricing/$id');
    return _parseResponseData(
      response,
      (responseData) => LogisticCustomerInvoiceData.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<LogisticCustomerInvoiceFilterData> getLogisticCustomerInvoiceFilterData() async {
    final response = await _dioClient.get<dynamic>('/v1/logistic/pricing/filter-data/');
    return _parseResponseData(
      response,
      (responseData) => LogisticCustomerInvoiceFilterData.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<void> deleteLogisticCustomerInvoice(int id) async {
    await _dioClient.delete<dynamic>('/v1/logistic/pricing/$id/');
  }

  Future<LogisticCustomerInvoiceFormData> getLogisticCustomerInvoiceFormData(int? id) async {
    final response = await _dioClient.get<dynamic>(
      id == null ? '/v1/logistic/pricing/form-data/' : '/v1/logistic/pricing/$id/form-data/',
    );
    return _parseResponseData(
      response,
      (responseData) => LogisticCustomerInvoiceFormData.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<LogisticInvoiceFormData> getLogisticInvoiceFormData(int? id) async {
    final response = await _dioClient.get<dynamic>(
      id == null ? '/v1/logistic/invoice/form-data/' : '/v1/logistic/invoice/$id/form-data/',
    );
    return _parseResponseData(
      response,
      (responseData) => LogisticInvoiceFormData.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<LogisticCustomerInvoiceData> createLogisticCustomerInvoice(
    CreateUpdateLogisticCustomerInvoiceRequest request,
  ) async {
    final response = await _dioClient.post<dynamic>('/v1/logistic/pricing/', data: request.toJson());
    return _parseResponseData(
      response,
      (responseData) => LogisticCustomerInvoiceData.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<LogisticCustomerInvoiceData> updateLogisticCustomerInvoice(
    int id,
    CreateUpdateLogisticCustomerInvoiceRequest request,
  ) async {
    final response = await _dioClient.put<dynamic>('/v1/logistic/pricing/$id/', data: request.toJson());
    return _parseResponseData(
      response,
      (responseData) => LogisticCustomerInvoiceData.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<LogisticInvoiceData> createLogisticInvoice(CreateLogisticInvoiceRequest request) async {
    final response = await _dioClient.post<dynamic>('/v1/logistic/invoice/', data: request.toJson());
    return _parseResponseData(
      response,
      (responseData) => LogisticInvoiceData.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<void> updateLogisticInvoice(int id, UpdateLogisticInvoiceRequest request) async {
    await _dioClient.put<dynamic>('/v1/logistic/invoice/$id/', data: request.toJson());
  }

  Future<LogisticPhotoCategoryData> createLogisticPhotoCategory(
    CreateUpdateLogisticPhotoCategoryRequest request,
  ) async {
    final response = await _dioClient.post<dynamic>('/v1/logistic/vehicle-photo-category/', data: request.toJson());
    return _parseResponseData(
      response,
      (responseData) => LogisticPhotoCategoryData.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<LogisticPhotoCategoryData> updateLogisticPhotoCategory(
    int id,
    CreateUpdateLogisticPhotoCategoryRequest request,
  ) async {
    final response = await _dioClient.put<dynamic>('/v1/logistic/vehicle-photo-category/$id/', data: request.toJson());
    return _parseResponseData(
      response,
      (responseData) => LogisticPhotoCategoryData.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<LogisticDeliveryStatusData> createLogisticDeliveryStatus(
    CreateUpdateLogisticDeliveryStatusRequest request,
  ) async {
    final response = await _dioClient.post<dynamic>('/v1/logistic/delivery-status/', data: request.toJson());
    return _parseResponseData(
      response,
      (responseData) => LogisticDeliveryStatusData.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<LogisticDeliveryStatusData> updateLogisticDeliveryStatus(
    int id,
    CreateUpdateLogisticDeliveryStatusRequest request,
  ) async {
    final response = await _dioClient.put<dynamic>('/v1/logistic/delivery-status/$id/', data: request.toJson());
    return _parseResponseData(
      response,
      (responseData) => LogisticDeliveryStatusData.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<LogisticDestinationData> createLogisticDestination(CreateUpdateLogisticDestinationRequest request) async {
    final response = await _dioClient.post<dynamic>('/v1/logistic/destination/', data: request.toJson());
    return _parseResponseData(
      response,
      (responseData) => LogisticDestinationData.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<LogisticDestinationData> updateLogisticDestination(
    int id,
    CreateUpdateLogisticDestinationRequest request,
  ) async {
    final response = await _dioClient.put<dynamic>('/v1/logistic/destination/$id/', data: request.toJson());
    return _parseResponseData(
      response,
      (responseData) => LogisticDestinationData.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<List<LogisticVehicleData>> searchLogisticVehicles(int invoiceId, String query) async {
    final response = await _dioClient.post<dynamic>(
      '/v1/logistic/invoice/$invoiceId/search-vehicle/',
      data: {'vin': query},
    );
    return _parseResponseData(response, (responseData) => _parseList(responseData, LogisticVehicleData.fromJson));
  }

  Future<InvoiceUrlData> generateLogisticInvoiceDownloadUrl(int id) async {
    final response = await _dioClient.get<dynamic>('/v1/logistic/invoice/$id/generate/');
    return _parseResponseData(
      response,
      (responseData) => InvoiceUrlData.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<int> getLogisticVehiclesCount() async {
    final response = await _dioClient.get<dynamic>('/v1/logistic/vehicle/count');
    return _parseResponseData(response, (responseData) {
      if (responseData case {'count': int count}) {
        return count;
      }
      return 0;
    });
  }

  Future<int> getLogisticInvoicesCount() async {
    final response = await _dioClient.get<dynamic>('/v1//logistic/invoice/count');
    return _parseResponseData(response, (responseData) {
      if (responseData case {'count': int count}) {
        return count;
      }
      return 0;
    });
  }

  Future<LogisticVehicleStatusCount> getLogisticVehicleStatusCount() async {
    final response = await _dioClient.get<dynamic>('/v1/logistic/vehicle/vehicle-status-count');
    return _parseResponseData(
      response,
      (responseData) => LogisticVehicleStatusCount.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<int> getLogisticMyVehicleTasksCount() async {
    final response = await _dioClient.get<dynamic>('/v1/logistic/vehicle-task/my/count');
    return _parseResponseData(response, (responseData) {
      if (responseData case {'count': int count}) {
        return count;
      }
      return 0;
    });
  }

  Future<LogisticVehicleStatusList> getLogisticVehicleStatusList(String type) async {
    final response = await _dioClient.get<dynamic>(
      '/v1/logistic/vehicle/by-status-type/',
      queryParameters: {'status_type': type},
    );
    return _parseResponseData(
      response,
      (responseData) => LogisticVehicleStatusList.fromJson(responseData as Map<String, dynamic>),
    );
  }

  //endregion ---------------------------------------- Logistic ----------------------------------------

  //region ---------------------------------------- Shipment ----------------------------------------

  Future<ShipmentDataList> getShipmentList(ShipmentListRequest request) async {
    final response = await _dioClient.get<dynamic>('/v1/logistic/shipment/', queryParameters: request.toJson());
    return _parseResponseData(
      response,
      (responseData) => ShipmentDataList.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<CustomerShipmentDataList> getUserShipmentList(ShipmentListRequest request) async {
    final response = await _dioClient.get<dynamic>(
      '/v1//logistic/shipment/user-shipments/',
      queryParameters: request.toJson(),
    );
    return _parseResponseData(
      response,
      (responseData) => CustomerShipmentDataList.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<ShipmentData> getShipmentData(int id) async {
    final response = await _dioClient.get<dynamic>('/v1/logistic/shipment/$id');
    return _parseResponseData(response, (responseData) => ShipmentData.fromJson(responseData as Map<String, dynamic>));
  }

  Future<ShipmentFormData> getShipmentFormData(int? id) async {
    final response = await _dioClient.get<dynamic>(
      id == null ? '/v1/logistic/shipment/form-data/' : '/v1/logistic/shipment/$id/form-data/',
    );
    return _parseResponseData(
      response,
      (responseData) => ShipmentFormData.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<PartialShipmentData> createShipment(CreateShipmentRequestData request) async {
    final response = await _dioClient.post<dynamic>('/v1/logistic/shipment/', data: request.toJson());
    return _parseResponseData(
      response,
      (responseData) => PartialShipmentData.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<void> updateShipment(int id, UpdateShipmentRequestData request) async {
    await _dioClient.put<dynamic>('/v1/logistic/shipment/$id/', data: request.toJson());
  }

  Future<void> deleteShipment(int id) async {
    await _dioClient.delete<dynamic>('/v1/logistic/shipment/$id/');
  }

  Future<void> deleteShipmentType(int id) async {
    await _dioClient.delete<dynamic>('/v1/logistic/shipment-type/$id/');
  }

  Future<void> deleteShipmentCompany(int id) async {
    await _dioClient.delete<dynamic>('/v1/logistic/shipment-company/$id/');
  }

  Future<void> deleteVehicleTaskType(int id) async {
    await _dioClient.delete<dynamic>('/v1/logistic/vehicle-task-type/$id/');
  }

  Future<ShipmentTypeDataList> getShipmentTypeList(ShipmentListRequest request) async {
    final response = await _dioClient.get<dynamic>('/v1/logistic/shipment-type', queryParameters: request.toJson());
    return _parseResponseData(
      response,
      (responseData) => ShipmentTypeDataList.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<ShipmentTypeData> getShipmentTypeData(int id) async {
    final response = await _dioClient.get<dynamic>('/v1/logistic/shipment-type/$id/');
    return _parseResponseData(
      response,
      (responseData) => ShipmentTypeData.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<ShipmentTypeFormData> getShipmentTypeFormData(int? id) async {
    final response = await _dioClient.get<dynamic>(
      id == null ? '/v1/logistic/shipment-type/form-data/' : '/v1/logistic/shipment-type/$id/form-data/',
    );
    return _parseResponseData(
      response,
      (responseData) => ShipmentTypeFormData.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<ShipmentTypeData> createShipmentType(CreateUpdateShipmentTypeRequestData request) async {
    final response = await _dioClient.post<dynamic>('/v1/logistic/shipment-type/', data: request.toJson());
    return _parseResponseData(
      response,
      (responseData) => ShipmentTypeData.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<ShipmentTypeData> updateShipmentType(int id, CreateUpdateShipmentTypeRequestData request) async {
    final response = await _dioClient.put<dynamic>('/v1/logistic/shipment-type/$id/', data: request.toJson());
    return _parseResponseData(
      response,
      (responseData) => ShipmentTypeData.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<ShipmentCompanyDataList> getShipmentCompanyList(ShipmentListRequest request) async {
    final response = await _dioClient.get<dynamic>('/v1/logistic/shipment-company/', queryParameters: request.toJson());
    return _parseResponseData(
      response,
      (responseData) => ShipmentCompanyDataList.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<ShipmentCompanyData> getShipmentCompanyData(int id) async {
    final response = await _dioClient.get<dynamic>('/v1/logistic/shipment-company/$id/');
    return _parseResponseData(
      response,
      (responseData) => ShipmentCompanyData.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<ShipmentCompanyFormData> getShipmentCompanyFormData(int? id) async {
    final response = await _dioClient.get<dynamic>(
      id == null ? '/v1/logistic/shipment-company/form-data/' : '/v1/logistic/shipment-company/$id/form-data/',
    );
    return _parseResponseData(
      response,
      (responseData) => ShipmentCompanyFormData.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<ShipmentCompanyData> createShipmentCompany(CreateUpdateShipmentCompanyRequestData request) async {
    final response = await _dioClient.post<dynamic>('/v1/logistic/shipment-company/', data: request.toJson());
    return _parseResponseData(
      response,
      (responseData) => ShipmentCompanyData.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<ShipmentCompanyData> updateShipmentCompany(int id, CreateUpdateShipmentCompanyRequestData request) async {
    final response = await _dioClient.put<dynamic>('/v1/logistic/shipment-company/$id/', data: request.toJson());
    return _parseResponseData(
      response,
      (responseData) => ShipmentCompanyData.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<VehicleTaskTypeDataList> getVehicleTaskTypeList(ShipmentListRequest request) async {
    final response = await _dioClient.get<dynamic>(
      '/v1/logistic/vehicle-task-type/',
      queryParameters: request.toJson(),
    );
    return _parseResponseData(
      response,
      (responseData) => VehicleTaskTypeDataList.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<VehicleTaskTypeData> getVehicleTaskTypeData(int id) async {
    final response = await _dioClient.get<dynamic>('/v1/logistic/vehicle-task-type/$id/');
    return _parseResponseData(
      response,
      (responseData) => VehicleTaskTypeData.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<VehicleTaskTypeFormData> getVehicleTaskTypeFormData(int? id) async {
    final response = await _dioClient.get<dynamic>(
      id == null ? '/v1/logistic/vehicle-task-type/form-data/' : '/v1/logistic/vehicle-task-type/$id/form-data/',
    );
    return _parseResponseData(
      response,
      (responseData) => VehicleTaskTypeFormData.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<VehicleTaskTypeData> createVehicleTaskType(CreateUpdateVehicleTaskTypeRequestData request) async {
    final response = await _dioClient.post<dynamic>('/v1/logistic/vehicle-task-type/', data: request.toJson());
    return _parseResponseData(
      response,
      (responseData) => VehicleTaskTypeData.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<VehicleTaskTypeData> updateVehicleTaskType(int id, CreateUpdateVehicleTaskTypeRequestData request) async {
    final response = await _dioClient.put<dynamic>('/v1/logistic/vehicle-task-type/$id/', data: request.toJson());
    return _parseResponseData(
      response,
      (responseData) => VehicleTaskTypeData.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<List<LogisticVehicleData>> searchShipmentVehicles(
    int shipmentId,
    String query, {
    required int shipmentTypeId,
    bool withoutShipmentType = false,
  }) async {
    final response = await _dioClient.post<dynamic>(
      '/v1/logistic/shipment/$shipmentId/search-vehicle/',
      data: {
        'vin': query,
        'shipment_type': shipmentTypeId,
        'vehicle_without_current_shipment_type': withoutShipmentType,
      },
    );
    return _parseResponseData(response, (responseData) => _parseList(responseData, LogisticVehicleData.fromJson));
  }

  //endregion ---------------------------------------- Shipment ----------------------------------------

  //region ---------------------------------------- Finance ----------------------------------------

  Future<FinanceInvoiceList> getFinanceCustomerInvoiceList(FinanceCustomerInvoiceListRequest request) async {
    final response = await _dioClient.get<dynamic>('/v1/finance/customer-invoice/', queryParameters: request.toJson());
    return _parseResponseData(
      response,
      (responseData) => FinanceInvoiceList.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<FinanceInvoiceFormData> getFinanceCustomerInvoiceFormData(int? id) async {
    final response = await _dioClient.get<dynamic>(
      id == null ? '/v1/finance/customer-invoice/form-data/' : '/v1/finance/customer-invoice/$id/form-data/',
    );
    return _parseResponseData(
      response,
      (responseData) => FinanceInvoiceFormData.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<FinanceInvoiceFilterData> getFinanceCustomerInvoiceFilter() async {
    final response = await _dioClient.get<dynamic>('/v1/finance/customer-invoice/filter-data/');
    return _parseResponseData(
      response,
      (responseData) => FinanceInvoiceFilterData.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<PartialFinanceInvoiceData> createFinanceCustomerInvoice(CreateUpdateFinanceInvoiceRequestData request) async {
    final response = await _dioClient.post<dynamic>('/v1/finance/customer-invoice/', data: request.toJson());
    return _parseResponseData(
      response,
      (responseData) => PartialFinanceInvoiceData.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<PartialFinanceInvoiceData> updateFinanceCustomerInvoice(
    int id,
    CreateUpdateFinanceInvoiceRequestData request,
  ) async {
    final response = await _dioClient.put<dynamic>('/v1/finance/customer-invoice/$id/', data: request.toJson());
    return _parseResponseData(
      response,
      (responseData) => PartialFinanceInvoiceData.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<FinanceInvoiceList> getFinanceMyInvoiceList(FinanceMyInvoiceListRequest request) async {
    final response = await _dioClient.get<dynamic>(
      '/v1/finance/customer-invoice/my/',
      queryParameters: request.toJson(),
    );
    return _parseResponseData(
      response,
      (responseData) => FinanceInvoiceList.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<FinanceInvoiceTemplateList> getFinanceInvoiceTemplateList(FinanceTemplateListRequest request) async {
    final response = await _dioClient.get<dynamic>(
      '/v1/finance/customer-invoice-detail-template/',
      queryParameters: request.toJson(),
    );
    return _parseResponseData(
      response,
      (responseData) => FinanceInvoiceTemplateList.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<void> deleteFinanceCustomerInvoice(int id) async {
    await _dioClient.delete<dynamic>('/v1/finance/customer-invoice/$id/');
  }

  Future<void> deleteFinanceInvoiceTemplate(int id) async {
    await _dioClient.delete<dynamic>('/v1/finance/customer-invoice-detail-template/$id/');
  }

  Future<FinanceInvoiceTemplateData> createFinanceInvoiceTemplate(
    CreateUpdateInvoiceTemplateRequestData request,
  ) async {
    final response = await _dioClient.post<dynamic>(
      '/v1/finance/customer-invoice-detail-template/',
      data: request.toJson(),
    );
    return _parseResponseData(
      response,
      (responseData) => FinanceInvoiceTemplateData.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<FinanceInvoiceTemplateData> updateFinanceInvoiceTemplate(
    int id,
    CreateUpdateInvoiceTemplateRequestData request,
  ) async {
    final response = await _dioClient.put<dynamic>(
      '/v1/finance/customer-invoice-detail-template/$id/',
      data: request.toJson(),
    );
    return _parseResponseData(
      response,
      (responseData) => FinanceInvoiceTemplateData.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<InvoiceUrlData> generateFinanceInvoiceDownloadUrl(int id) async {
    final response = await _dioClient.get<dynamic>('/v1/finance/customer-invoice/$id/generate/');
    return _parseResponseData(
      response,
      (responseData) => InvoiceUrlData.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<FinanceInvoicesCount> getFinanceCustomerInvoicesCount() async {
    final response = await _dioClient.get<dynamic>('/v1/finance/customer-invoice/my-count-all-status');
    return _parseResponseData(
      response,
      (responseData) => FinanceInvoicesCount.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<CustomerFinanceInvoiceList> getFinanceStatusWiseInvoiceList(
    FinanceStatusWiseInvoiceListRequest request,
  ) async {
    final response = await _dioClient.get<dynamic>(
      '/v1/finance/customer-invoice/my-count-by-status',
      queryParameters: request.toJson(),
    );
    return _parseResponseData(
      response,
      (responseData) => CustomerFinanceInvoiceList.fromJson(responseData as Map<String, dynamic>),
    );
  }

  //endregion ---------------------------------------- Finance ----------------------------------------

  //region ---------------------------------------- Users ----------------------------------------
  Future<UserList> getUsersList(UserListRequest request) async {
    final response = await _dioClient.get<dynamic>('/v1/user/user/', queryParameters: request.toJson());
    return _parseResponseData(response, (responseData) => UserList.fromJson(responseData as Map<String, dynamic>));
  }

  Future<UserData> getUserData(int id) async {
    final response = await _dioClient.get<dynamic>('/v1/user/user/$id');
    return _parseResponseData(response, (responseData) => UserData.fromJson(responseData as Map<String, dynamic>));
  }

  Future<UsersFilterData> getUsersFilter() async {
    final response = await _dioClient.get<dynamic>('/v1/user/user/filter-data/');
    return _parseResponseData(
      response,
      (responseData) => UsersFilterData.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<UsersFormData> getUsersFormData(int? id) async {
    final response = await _dioClient.get<dynamic>(
      id == null ? '/v1/user/user/form-data/' : '/v1/user/user/$id/form-data/',
    );
    return _parseResponseData(response, (responseData) => UsersFormData.fromJson(responseData as Map<String, dynamic>));
  }

  Future<GroupList> getGroupList(GroupListRequest request) async {
    final response = await _dioClient.get<dynamic>('/v1/user/group/', queryParameters: request.toJson());
    return _parseResponseData(response, (responseData) => GroupList.fromJson(responseData as Map<String, dynamic>));
  }

  Future<GroupData> getGroupData(int id) async {
    final response = await _dioClient.get<dynamic>('/v1/user/group/$id');
    return _parseResponseData(response, (responseData) => GroupData.fromJson(responseData as Map<String, dynamic>));
  }

  Future<GroupData> createGroup(CreateUpdateGroupRequest request) async {
    final response = await _dioClient.post<dynamic>('/v1/user/group/', data: request.toJson());
    return _parseResponseData(response, (responseData) => GroupData.fromJson(responseData as Map<String, dynamic>));
  }

  Future<GroupData> updateGroup(int id, CreateUpdateGroupRequest request) async {
    final response = await _dioClient.put<dynamic>('/v1/user/group/$id/', data: request.toJson());
    return _parseResponseData(response, (responseData) => GroupData.fromJson(responseData as Map<String, dynamic>));
  }

  Future<UserData> createUser(CreateUpdateUserRequest request) async {
    final response = await _dioClient.post<dynamic>('/v1/user/user/', data: request.toJson());
    return _parseResponseData(response, (responseData) => UserData.fromJson(responseData as Map<String, dynamic>));
  }

  Future<UserData> updateUser(int id, CreateUpdateUserRequest request) async {
    final response = await _dioClient.put<dynamic>('/v1/user/user/$id/', data: request.toJson());
    return _parseResponseData(response, (responseData) => UserData.fromJson(responseData as Map<String, dynamic>));
  }

  Future<void> deleteUser(int id) async {
    await _dioClient.delete<dynamic>('/v1/user/user/$id/');
  }

  Future<void> deleteGroup(int id) async {
    await _dioClient.delete<dynamic>('/v1/user/group/$id/');
  }

  //endregion ---------------------------------------- Users ----------------------------------------

  Future<FileAttachment> uploadFile(String type, XFile file) async {
    final bytes = await file.readAsBytes();
    final mimeType = file.mimeType ?? mime.lookupMimeType(file.name, headerBytes: bytes);
    MultipartFile multipartFile = MultipartFile.fromBytes(
      bytes,
      filename: file.name,
      contentType: mimeType == null ? null : MediaType.parse(mimeType),
    );
    final formData = FormData.fromMap({'type': type, 'file': multipartFile});

    final response = await _dioClient.post<dynamic>('/v1/main/file/', data: formData);
    return _parseResponseData(
      response,
      (responseData) => FileAttachment.fromJson(responseData as Map<String, dynamic>),
    );
  }
}
