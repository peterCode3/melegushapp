import 'package:flutter/foundation.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/data/model/logistic/delivery_status_model.dart';

typedef DeliveryStatusDetailState = DataState<LogisticDeliveryStatusData>;

final class DeliveryStatusDetailCubit extends BaseCubit<DeliveryStatusDetailState> {
  DeliveryStatusDetailCubit({required this.id, required this.logisticRepository, LogisticDeliveryStatusData? deliveryStatusData})
    : super(DeliveryStatusDetailState(data: deliveryStatusData));

  final int id;
  @protected
  final LogisticRepository logisticRepository;

  Future<void> fetch() async {
    final result = await processRequest(
      () => logisticRepository.getDeliveryStatusData(id),
      loadingHandler: (loading) => emit(state.copyWith(loading: loading)),
      errorHandler: (error, stackTrace) => emit(state.copyWith(error: error)),
    );
    if (result != null) {
      emit(state.copyWith(data: result));
    }
  }
}
