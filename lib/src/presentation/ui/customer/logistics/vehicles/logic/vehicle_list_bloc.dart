import 'package:flutter/foundation.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/presentation/logic/pagination.dart';

final class LogisticVehicleListBloc extends PaginationListBloc<LogisticVehicleData> {
  LogisticVehicleListBloc({required this.logisticRepository});

  @protected
  final LogisticRepository logisticRepository;

  @override
  Future<PaginationListResult<LogisticVehicleData>> fetchData({
    required int page,
    required String searchQuery,
  }) async {
    final response = await logisticRepository.getVehicles(page: page, pageSize: 20, searchQuery: searchQuery);
    return PaginationListResult(results: response.results, page: response.page);
  }
}
