import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/data/model/shipment/shipment_company_model.dart';
import 'package:melegush/src/data/model/shipment/shipment_model.dart';
import 'package:melegush/src/data/model/shipment/shipment_type_model.dart';
import 'package:melegush/src/data/model/shipment/vehicle_task_type_model.dart';

import '../services/network/request/logistic.dart';

final class ShipmentRepository extends BaseRepository {
  ShipmentRepository({required ApiService apiService}) : _apiService = apiService;

  final ApiService _apiService;

  Future<ShipmentDataList> getShipments({int page = 1, int pageSize = 10, String? searchQuery}) async {
    final responseData = await _apiService.getShipmentList(
      LogisticVehicleListRequest(
        page: page,
        pageSize: pageSize,
        search: searchQuery?.isEmpty ?? true ? null : searchQuery,
      ),
    );
    return responseData;
  }

  Future<ShipmentData> getShipmentData(int id) async {
    final responseData = await _apiService.getShipmentData(id);
    return responseData;
  }

  Future<ShipmentTypeDataList> getShipmentsTypes({int page = 1, int pageSize = 10, String? searchQuery}) async {
    final responseData = await _apiService.getShipmentTypeList(
      LogisticVehicleListRequest(
        page: page,
        pageSize: pageSize,
        search: searchQuery?.isEmpty ?? true ? null : searchQuery,
      ),
    );
    return responseData;
  }

  Future<ShipmentTypeData> getShipmentTypeData(int id) async {
    final responseData = await _apiService.getShipmentTypeData(id);
    return responseData;
  }

  Future<ShipmentCompanyDataList> getShipmentsCompany({int page = 1, int pageSize = 10, String? searchQuery}) async {
    final responseData = await _apiService.getShipmentCompanyList(
      LogisticVehicleListRequest(
        page: page,
        pageSize: pageSize,
        search: searchQuery?.isEmpty ?? true ? null : searchQuery,
      ),
    );
    return responseData;
  }

  Future<ShipmentCompanyData> getShipmentCompanyData(int id) async {
    final responseData = await _apiService.getShipmentCompanyData(id);
    return responseData;
  }

  Future<VehicleTaskTypeDataList> getVehicleTaskTypes({int page = 1, int pageSize = 10, String? searchQuery}) async {
    final responseData = await _apiService.getVehicleTaskTypeList(
      LogisticVehicleListRequest(
        page: page,
        pageSize: pageSize,
        search: searchQuery?.isEmpty ?? true ? null : searchQuery,
      ),
    );
    return responseData;
  }

  Future<VehicleTaskTypeData> getVehicleTaskTypesData(int id) async {
    final responseData = await _apiService.getVehicleTaskTypeData(id);
    return responseData;
  }
}
