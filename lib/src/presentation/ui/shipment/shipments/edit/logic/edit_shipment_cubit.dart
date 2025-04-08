import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';

import 'edit_shipment_state.dart';

final class EditShipmentCubit extends BaseCubit<EditShipmentState> {
  EditShipmentCubit({
    required this.id,
    required this.data,
    required LoadingHandler loadingHandler,
    required this.shipmentRepository,
  }) : _loadingHandler = loadingHandler,
       super(
         EditShipmentState(
           /*nameInput: data == null ? const LogisticInvoiceNameInput.pure() : LogisticInvoiceNameInput.dirty(data.name),
           templateInput:
               data == null
                   ? const LogisticInvoiceTemplateInput.pure()
                   : LogisticInvoiceTemplateInput.dirty(data.template),
           dateTimeInput:
               data == null
                   ? const LogisticInvoiceDateTimeInput.pure()
                   : LogisticInvoiceDateTimeInput.dirty(data.datetime),*/
         ),
       ) {
    Timer.run(fetchFormData);
  }

  final int id;
  ShipmentData? data;
  final LoadingHandler _loadingHandler;
  @protected
  final ShipmentRepository shipmentRepository;

  Future<void> fetchFormData() async {
    final result = await processRequest(
      () => shipmentRepository.getShipmentFormData(id),
      loadingHandler: _loadingHandler.handleLoading,
      errorHandler: (error, stackTrace) => emit(state.copyWith(formData: state.formData.copyWith(error: error))),
    );

    if (result != null) {
      EditShipmentState updatedState = state.copyWith(formData: DataState(data: result));
      if (result.data != null) {
        final shipmentData = result.data!;
        updatedState = updatedState.copyWith(
          typeInput: ShipmentTypeInput.dirty(shipmentData.shipmentType),
          companyInput: ShipmentCompanyInput.dirty(shipmentData.company),
          dateTimeInput: ShipmentDateTimeInput.dirty(shipmentData.datetime),
          completeDateTimeInput: ShipmentDateTimeInput.dirty(shipmentData.completeDatetime),
        );
      }

      emit(updatedState);
    }
  }

  void onCompanyChanged(int value) {
    emit(state.copyWith(companyInput: ShipmentCompanyInput.dirty(value)));
  }

  void onDateTimeChanged(DateTime? value) {
    emit(state.copyWith(dateTimeInput: ShipmentDateTimeInput.dirty(value)));
  }

  void onCompleteDateTimeChanged(DateTime? value) {
    emit(state.copyWith(completeDateTimeInput: ShipmentDateTimeInput.dirty(value)));
  }

  void onCompleteChanged(bool value) {
    emit(state.copyWith(completed: value));
  }

  void onVehicleAdded(LogisticVehicleData data) {
    final vehicles = [...state.vehicles, data];
    emit(state.copyWith(vehicles: vehicles));
  }

  void onVehicleRemoved(int index) {
    final vehicles = [...state.vehicles];
    vehicles.removeAt(index);
    emit(state.copyWith(vehicles: vehicles));
  }

  Future<void> save() async {
    if (state.isNotValid) return;

    /*try {
      emit(state.copyWith(status: const ProgressStatus.processing()));
      final result = await processRequest(
        () => logisticRepository.updateInvoice(
          id: id,
          name: state.nameInput.value.trim(),
          template: state.templateInput.value!,
          datetime: state.dateTimeInput.value!.toUtc().toIso8601String(),
          consignee: state.consigneeInput.value,
          destination: state.destinationInput.value,
          header: state.headerInput.value,
          footer: state.footerInput.value,
          vehicles: state.vehicles.map((e) => e.id).toList(growable: false),
        ),
        loadingHandler: _loadingHandler.handleLoading,
        throwOnError: true,
      );
      if (result != null) {
        emit(state.copyWith(status: ProgressStatus.success(result)));
      }
    } catch (error, stackTrace) {
      emit(state.copyWith(status: ProgressStatus.failed(error)));
      handleError(error, stackTrace);
    }*/
  }
}
