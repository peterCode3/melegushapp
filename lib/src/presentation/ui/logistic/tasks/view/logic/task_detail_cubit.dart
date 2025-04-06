import 'package:flutter/foundation.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/data/model/logistic/vehicle_task_model.dart';

typedef TaskDetailState = DataState<LogisticVehicleTaskData>;

final class TaskDetailCubit extends BaseCubit<TaskDetailState> {
  TaskDetailCubit({required this.id, required this.logisticRepository, LogisticVehicleTaskData? taskData})
    : super(TaskDetailState(data: taskData));

  final int id;
  @protected
  final LogisticRepository logisticRepository;

  Future<void> fetch() async {
    final result = await processRequest(
      () => logisticRepository.getVehicleTaskData(id),
      loadingHandler: (loading) => emit(state.copyWith(loading: loading)),
      errorHandler: (error, stackTrace) => emit(state.copyWith(error: error)),
    );
    if (result != null) {
      emit(state.copyWith(data: result));
    }
  }
}
