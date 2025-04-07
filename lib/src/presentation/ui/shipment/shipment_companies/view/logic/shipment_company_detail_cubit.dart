import 'package:flutter/foundation.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/repository/shipment_repository.dart';

import '../../../../../../data/model/shipment/shipment_company_model.dart';

typedef ShipmentCompanyDetailState = DataState<ShipmentCompanyData>;

final class ShipmentCompanyDetailCubit extends BaseCubit<ShipmentCompanyDetailState> {
  ShipmentCompanyDetailCubit({
    required this.id,
    required this.shipmentRepository,
    ShipmentCompanyData? shipmentCompanyData,
  }) : super(ShipmentCompanyDetailState(data: shipmentCompanyData));

  final int id;
  @protected
  final ShipmentRepository shipmentRepository;

  Future<void> fetch() async {
    final result = await processRequest(
      () => shipmentRepository.getShipmentCompanyData(id),
      loadingHandler: (loading) => emit(state.copyWith(loading: loading)),
      errorHandler: (error, stackTrace) => emit(state.copyWith(error: error)),
    );
    if (result != null) {
      emit(state.copyWith(data: result));
    }
  }
}
