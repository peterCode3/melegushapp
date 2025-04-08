import 'package:flutter/foundation.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';

typedef SearchVehicleState = ListState<LogisticVehicleData>;

final class SearchVehicleCubit extends BaseCubit<SearchVehicleState> {
  SearchVehicleCubit({required this.logisticRepository, required this.invoiceId}) : super(const SearchVehicleState());

  final int invoiceId;
  @protected
  final LogisticRepository logisticRepository;

  Future<void> search(String query) async {
    final result = await processRequest(
      () => logisticRepository.searchVehicles(invoiceId, query),
      loadingHandler: (loading) => emit(state.copyWith(loading: loading)),
      errorHandler: (error, stackTrace) => emit(state.copyWith(error: error)),
    );
    emit(state.copyWith(data: result));
  }
}
