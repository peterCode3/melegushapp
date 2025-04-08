import 'package:flutter/foundation.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';

typedef SearchVehicleState = ListState<LogisticVehicleData>;

final class ShipmentSearchVehicleCubit extends BaseCubit<SearchVehicleState> {
  ShipmentSearchVehicleCubit({required this.shipmentId, required this.shipmentTypeId, required this.shipmentRepository})
    : super(const SearchVehicleState());

  final int shipmentId;
  final int shipmentTypeId;
  @protected
  final ShipmentRepository shipmentRepository;

  Future<void> search(String query, bool withoutShipmentType) async {
    final result = await processRequest(
      () => shipmentRepository.searchVehicles(
        shipmentId,
        query,
        shipmentTypeId: shipmentTypeId,
        withoutShipmentType: withoutShipmentType,
      ),
      loadingHandler: (loading) => emit(state.copyWith(loading: loading)),
      errorHandler: (error, stackTrace) => emit(state.copyWith(error: error)),
    );
    emit(state.copyWith(data: result));
  }
}
