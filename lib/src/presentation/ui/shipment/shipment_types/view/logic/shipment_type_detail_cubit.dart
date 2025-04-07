import 'package:flutter/foundation.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/model/shipment/shipment_model.dart';
import 'package:melegush/src/data/repository/shipment_repository.dart';

import '../../../../../../data/model/shipment/shipment_type_model.dart';

typedef ShipmentTypeDetailState = DataState<ShipmentTypeData>;

final class ShipmentTypeDetailCubit extends BaseCubit<ShipmentTypeDetailState> {
  ShipmentTypeDetailCubit({required this.id, required this.shipmentRepository, ShipmentTypeData? shipmentTypeData})
    : super(ShipmentTypeDetailState(data: shipmentTypeData));

  final int id;
  @protected
  final ShipmentRepository shipmentRepository;

  Future<void> fetch() async {
    final result = await processRequest(
      () => shipmentRepository.getShipmentTypeData(id),
      loadingHandler: (loading) => emit(state.copyWith(loading: loading)),
      errorHandler: (error, stackTrace) => emit(state.copyWith(error: error)),
    );
    if (result != null) {
      emit(state.copyWith(data: result));
    }
  }
}
