import 'package:flutter/foundation.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/model/shipment/shipment_model.dart';
import 'package:melegush/src/data/repository/shipment_repository.dart';

typedef ShipmentDetailState = DataState<ShipmentData>;

final class ShipmentDetailCubit extends BaseCubit<ShipmentDetailState> {
  ShipmentDetailCubit({required this.id, required this.shipmentRepository, ShipmentData? shipmentData})
    : super(ShipmentDetailState(data: shipmentData));

  final int id;
  @protected
  final ShipmentRepository shipmentRepository;

  Future<void> fetch() async {
    final result = await processRequest(
      () => shipmentRepository.getShipmentData(id),
      loadingHandler: (loading) => emit(state.copyWith(loading: loading)),
      errorHandler: (error, stackTrace) => emit(state.copyWith(error: error)),
    );
    if (result != null) {
      emit(state.copyWith(data: result));
    }
  }
}
