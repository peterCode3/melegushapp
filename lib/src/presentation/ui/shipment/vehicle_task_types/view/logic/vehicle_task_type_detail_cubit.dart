import 'package:flutter/foundation.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/repository/shipment_repository.dart';

import '../../../../../../data/model/shipment/vehicle_task_type_model.dart';

typedef VehicleTaskTypeDetailState = DataState<VehicleTaskTypeData>;

final class VehicleTaskTypeDetailCubit extends BaseCubit<VehicleTaskTypeDetailState> {
  VehicleTaskTypeDetailCubit({
    required this.id,
    required this.shipmentRepository,
    VehicleTaskTypeData? vehicleTaskTypeData,
  }) : super(VehicleTaskTypeDetailState(data: vehicleTaskTypeData));

  final int id;
  @protected
  final ShipmentRepository shipmentRepository;

  Future<void> fetch() async {
    final result = await processRequest(
      () => shipmentRepository.getVehicleTaskTypesData(id),
      loadingHandler: (loading) => emit(state.copyWith(loading: loading)),
      errorHandler: (error, stackTrace) => emit(state.copyWith(error: error)),
    );
    if (result != null) {
      emit(state.copyWith(data: result));
    }
  }
}
