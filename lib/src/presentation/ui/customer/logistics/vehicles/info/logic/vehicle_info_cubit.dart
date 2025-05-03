import 'package:flutter/foundation.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';

typedef VehicleInfoState = DataState<LogisticVehicleData>;

final class VehicleInfoCubit extends BaseCubit<VehicleInfoState> {
  VehicleInfoCubit({required this.id, required this.logisticRepository, LogisticVehicleData? vehicleData})
    : super(VehicleInfoState(data: vehicleData));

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
