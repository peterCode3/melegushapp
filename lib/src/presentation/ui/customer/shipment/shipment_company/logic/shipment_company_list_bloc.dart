import 'package:flutter/foundation.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/presentation/logic/pagination.dart';

final class ShipmentCompanyListBloc extends PaginationListBloc<ShipmentCompanyData> {
  ShipmentCompanyListBloc({required this.shipmentRepository});

  @protected
  final ShipmentRepository shipmentRepository;

  @override
  Future<PaginationListResult<ShipmentCompanyData>> fetchData({required int page, required String searchQuery}) async {
    final response = await shipmentRepository.getShipmentsCompany(page: page, pageSize: 20, searchQuery: searchQuery);
    return PaginationListResult(results: response.results, page: response.page);
  }
}
