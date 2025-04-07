import 'package:flutter/foundation.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/data/model/logistic/destination_model.dart';

typedef DestinationDetailState = DataState<LogisticDestinationData>;

final class DestinationDetailCubit extends BaseCubit<DestinationDetailState> {
  DestinationDetailCubit({required this.id, required this.logisticRepository, LogisticDestinationData? destinationData})
    : super(DestinationDetailState(data: destinationData));

  final int id;
  @protected
  final LogisticRepository logisticRepository;

  Future<void> fetch() async {
    final result = await processRequest(
      () => logisticRepository.getDestinationData(id),
      loadingHandler: (loading) => emit(state.copyWith(loading: loading)),
      errorHandler: (error, stackTrace) => emit(state.copyWith(error: error)),
    );
    if (result != null) {
      emit(state.copyWith(data: result));
    }
  }
}
