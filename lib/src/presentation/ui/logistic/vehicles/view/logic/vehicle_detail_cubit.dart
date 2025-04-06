import 'package:flutter/foundation.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';

typedef VehicleDetailState = DataState<LogisticVehicleData>;

final class VehicleDetailCubit extends BaseCubit<VehicleDetailState> {
  VehicleDetailCubit({required this.id, required this.logisticRepository, LogisticVehicleData? vehicleData})
    : super(VehicleDetailState(data: vehicleData));

  final int id;
  @protected
  final LogisticRepository logisticRepository;

  Future<void> fetch() async {
    final result = await processRequest(
      () => logisticRepository.getVehicleData(id),
      loadingHandler: (loading) => emit(state.copyWith(loading: loading)),
      errorHandler: (error, stackTrace) => emit(state.copyWith(error: error)),
    );
    if (result != null) {
      emit(state.copyWith(data: result));
    }
  }
}
