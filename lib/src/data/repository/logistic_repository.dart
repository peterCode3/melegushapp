import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/data/model/logistic/destination_model.dart';

import '../services/network/request/logistic.dart';

final class LogisticRepository extends BaseRepository {
  LogisticRepository({required ApiService apiService}) : _apiService = apiService;

  final ApiService _apiService;

  Future<LogisticVehicleList> getVehicles({int page = 1, int pageSize = 10}) async {
    final responseData = await _apiService.getLogisticVehicles(
      LogisticVehicleListRequest(page: page, pageSize: pageSize),
    );
    return responseData;
  }

  Future<LogisticDestinationList> getDestinations({int page = 1, int pageSize = 20}) async {
    final responseData = await _apiService.getLogisticDestination();
    return responseData;
  }
}
