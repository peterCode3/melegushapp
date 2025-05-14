import 'package:flutter/foundation.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';

typedef DashboardState = DataState<DashboardData>;

final class DashboardCubit extends BaseCubit<DashboardState> {
  DashboardCubit({required this.dashboardRepository}) : super(const DashboardState());

  @protected
  final DashboardRepository dashboardRepository;

  Future<void> fetchData() async {
    emit(const DashboardState());
    final result = await processRequest(
      dashboardRepository.getDashboard,
      loadingHandler: (loading) => emit(state.copyWith(loading: loading)),
      errorHandler: (error, stackTrace) => emit(state.copyWith(error: error)),
    );
    if (result != null) {
      emit(state.copyWith(data: result));
    }
  }
}
