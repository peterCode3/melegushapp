import 'package:flutter/foundation.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';

typedef MyTaskDetailState = DataState<LogisticVehicleTaskDetail>;

final class MyTaskDetailCubit extends BaseCubit<MyTaskDetailState> {
  MyTaskDetailCubit({required this.id, required this.logisticRepository, LogisticVehicleTaskDetail? myTaskData})
    : super(MyTaskDetailState(data: myTaskData));

  final int id;
  @protected
  final LogisticRepository logisticRepository;

  Future<void> fetch() async {
    final result = await processRequest(
      () => logisticRepository.getMyVehicleTaskData(id),
      loadingHandler: (loading) => emit(state.copyWith(loading: loading)),
      errorHandler: (error, stackTrace) => emit(state.copyWith(error: error)),
    );
    if (result != null) {
      emit(state.copyWith(data: result));
    }
  }
}
