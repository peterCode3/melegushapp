import 'package:flutter/foundation.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/presentation/logic/pagination.dart';

final class LogisticDeliveryStatusListBloc extends PaginationListBloc<LogisticDeliveryStatusData> {
  LogisticDeliveryStatusListBloc({required this.logisticRepository});

  @protected
  final LogisticRepository logisticRepository;

  @override
  Future<PaginationListResult<LogisticDeliveryStatusData>> fetchData({
    required int page,
    required String searchQuery,
  }) async {
    final response = await logisticRepository.getDeliveryStatuses(page: page, pageSize: 20, searchQuery: searchQuery);
    return PaginationListResult(results: response.results, page: response.page);
  }
}
