import 'package:cross_file/cross_file.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';

import '../services/network/request/shipment.dart';

final class ShipmentRepository extends BaseRepository {
  ShipmentRepository({required ApiService apiService}) : _apiService = apiService;

  final ApiService _apiService;

  Future<ShipmentDataList> getShipments({int page = 1, int pageSize = 10, String? searchQuery}) async {
    final responseData = await _apiService.getShipmentList(
      ShipmentListRequest(page: page, pageSize: pageSize, search: searchQuery?.isEmpty ?? true ? null : searchQuery),
    );
    return responseData;
  }

  Future<CustomerShipmentDataList> getUserShipmentList({int page = 1, int pageSize = 10, String? searchQuery}) async {
    final responseData = await _apiService.getUserShipmentList(
      ShipmentListRequest(page: page, pageSize: pageSize, search: searchQuery?.isEmpty ?? true ? null : searchQuery),
    );
    return responseData;
  }

  Future<ShipmentData> getShipmentData(int id) async {
    final responseData = await _apiService.getShipmentData(id);
    return responseData;
  }

  Future<ShipmentFormData> getShipmentFormData(int? id) async {
    final responseData = await _apiService.getShipmentFormData(id);
    return responseData;
  }

  Future<void> deleteShipment(int id) async {
    await _apiService.deleteShipment(id);
  }

  Future<ShipmentTypeDataList> getShipmentsTypes({int page = 1, int pageSize = 10, String? searchQuery}) async {
    final responseData = await _apiService.getShipmentTypeList(
      ShipmentListRequest(page: page, pageSize: pageSize, search: searchQuery?.isEmpty ?? true ? null : searchQuery),
    );
    return responseData;
  }

  Future<ShipmentTypeData> getShipmentTypeData(int id) async {
    final responseData = await _apiService.getShipmentTypeData(id);
    return responseData;
  }

  Future<ShipmentTypeFormData> getShipmentTypeFormData(int? id) async {
    final responseData = await _apiService.getShipmentTypeFormData(id);
    return responseData;
  }

  Future<void> deleteShipmentType(int id) async {
    await _apiService.deleteShipmentType(id);
  }

  Future<ShipmentCompanyDataList> getShipmentsCompany({int page = 1, int pageSize = 10, String? searchQuery}) async {
    final responseData = await _apiService.getShipmentCompanyList(
      ShipmentListRequest(page: page, pageSize: pageSize, search: searchQuery?.isEmpty ?? true ? null : searchQuery),
    );
    return responseData;
  }

  Future<ShipmentCompanyData> getShipmentCompanyData(int id) async {
    final responseData = await _apiService.getShipmentCompanyData(id);
    return responseData;
  }

  Future<ShipmentCompanyFormData> getShipmentCompanyFormData(int? id) async {
    final responseData = await _apiService.getShipmentCompanyFormData(id);
    return responseData;
  }

  Future<void> deleteShipmentCompany(int id) async {
    await _apiService.deleteShipmentCompany(id);
  }

  Future<VehicleTaskTypeDataList> getVehicleTaskTypes({int page = 1, int pageSize = 10, String? searchQuery}) async {
    final responseData = await _apiService.getVehicleTaskTypeList(
      ShipmentListRequest(page: page, pageSize: pageSize, search: searchQuery?.isEmpty ?? true ? null : searchQuery),
    );
    return responseData;
  }

  Future<VehicleTaskTypeData> getVehicleTaskTypesData(int id) async {
    final responseData = await _apiService.getVehicleTaskTypeData(id);
    return responseData;
  }

  Future<VehicleTaskTypeFormData> getVehicleTaskTypeFormData(int? id) async {
    final responseData = await _apiService.getVehicleTaskTypeFormData(id);
    return responseData;
  }

  Future<void> deleteTaskType(int id) async {
    await _apiService.deleteVehicleTaskType(id);
  }

  Future<ShipmentCompanyData> createUpdateShipmentCompany({
    int? id,
    required String name,
    required List<int> shipmentType,
    XFile? icon,
    int? iconId,
  }) async {
    if (icon != null) {
      final attachment = await _apiService.uploadFile('destination_icon', icon);
      iconId = attachment.id;
    }
    final request = CreateUpdateShipmentCompanyRequestData(
      id: id,
      icon: iconId,
      name: name,
      shipmentType: shipmentType,
    );
    ShipmentCompanyData responseData;
    if (id == null) {
      responseData = await _apiService.createShipmentCompany(request);
    } else {
      responseData = await _apiService.updateShipmentCompany(id, request);
    }
    return responseData;
  }

  Future<ShipmentTypeData> createUpdateShipmentType({
    int? id,
    required LocalizedValue name,
    int? initialStatus,
    int? completeStatus,
    XFile? icon,
    int? iconId,
  }) async {
    if (icon != null) {
      final attachment = await _apiService.uploadFile('destination_icon', icon);
      iconId = attachment.id;
    }
    final request = CreateUpdateShipmentTypeRequestData(
      id: id,
      icon: iconId,
      name: name,
      completeStatus: completeStatus,
      initialStatus: initialStatus,
    );
    ShipmentTypeData responseData;
    if (id == null) {
      responseData = await _apiService.createShipmentType(request);
    } else {
      responseData = await _apiService.updateShipmentType(id, request);
    }
    return responseData;
  }

  Future<VehicleTaskTypeData> createUpdateVehicleTaskType({
    int? id,
    required LocalizedValue name,
    XFile? icon,
    required List<int> assignedTo,
    int? iconId,
  }) async {
    if (icon != null) {
      final attachment = await _apiService.uploadFile('vehicle_task_icon', icon);
      iconId = attachment.id;
    }
    final request = CreateUpdateVehicleTaskTypeRequestData(id: id, icon: iconId, name: name, assignedTo: assignedTo);
    VehicleTaskTypeData responseData;
    if (id == null) {
      responseData = await _apiService.createVehicleTaskType(request);
    } else {
      responseData = await _apiService.updateVehicleTaskType(id, request);
    }
    return responseData;
  }

  Future<PartialShipmentData> createShipment({required int shipmentType}) async {
    final request = CreateShipmentRequestData(
      shipmentType: shipmentType,
      datetime: DateTime.now().toUtc().toIso8601String(),
    );
    final responseData = await _apiService.createShipment(request);
    return responseData;
  }

  Future<List<LogisticVehicleData>> searchVehicles(
    int shipmentId,
    String vin, {
    required int shipmentTypeId,
    bool withoutShipmentType = false,
  }) async {
    final responseData = await _apiService.searchShipmentVehicles(
      shipmentId,
      vin,
      shipmentTypeId: shipmentTypeId,
      withoutShipmentType: withoutShipmentType,
    );
    return responseData;
  }

  Future<bool> updateShipment({
    required int id,
    required int shipmentType,
    required int company,
    required String datetime,
    required String? completeDatetime,
    required bool completed,
    required List<({int? id, int vehicle})> vehicles,
    required List<({int? id, String name, int? fileId, XFile? file})> documents,
  }) async {
    final List<Map<String, dynamic>> documentsMap = [];
    for (final document in documents) {
      int? fileId = document.fileId;
      if (fileId == null && document.file != null) {
        final attachment = await _apiService.uploadFile('shipment_document', document.file!);
        fileId = attachment.id;
      }
      if (fileId != null) {
        documentsMap.add({if (document.id != null) 'id': document.id, 'name': document.name, 'file': fileId});
      }
    }

    final request = UpdateShipmentRequestData(
      id: id,
      shipmentType: shipmentType,
      company: company,
      datetime: DateTime.now().toUtc().toIso8601String(),
      completeDatetime: completeDatetime,
      completed: completed,
      vehicles: vehicles.map((e) => {'id': id, 'vehicle': e.vehicle}).toList(),
      documents: documentsMap,
    );
    await _apiService.updateShipment(id, request);
    return true;
  }
}
