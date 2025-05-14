import 'package:flutter/foundation.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/presentation/logic/pagination.dart';

final class ShipmentListBloc extends PaginationListBloc<ShipmentData> {
  ShipmentListBloc({required this.shipmentRepository});

  @protected
  final ShipmentRepository shipmentRepository;

  @override
  Future<PaginationListResult<ShipmentData>> fetchData({required int page, required String searchQuery}) async {
    final response = await shipmentRepository.getUserShipmentList(page: page, pageSize: 20, searchQuery: searchQuery);
    return PaginationListResult(results: response.results, page: response.page);
  }
}
