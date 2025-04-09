import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/utils/utils.dart';

import 'edit_shipment_state.dart';

final class EditShipmentCubit extends BaseCubit<EditShipmentState> {
  EditShipmentCubit({
    required this.id,
    required this.data,
    required LoadingHandler loadingHandler,
    required this.shipmentRepository,
  }) : _loadingHandler = loadingHandler,
       super(const EditShipmentState()) {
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
          companyInput:
              shipmentData.company == null
                  ? const ShipmentCompanyInput.pure()
                  : ShipmentCompanyInput.dirty(shipmentData.company),
          dateTimeInput: ShipmentDateTimeInput.dirty(shipmentData.datetime),
          completeDateTimeInput:
              shipmentData.completeDatetime == null
                  ? const ShipmentDateTimeInput.pure()
                  : ShipmentDateTimeInput.dirty(shipmentData.completeDatetime),
          completed: shipmentData.completed,
          vehicles: shipmentData.vehicles.map((e) => e.vehicle).toList(),
          documents:
              shipmentData.documents
                  .map(
                    (e) => ShipmentDocumentForm(
                      id: e.id,
                      nameInput: ShipmentDocumentNameInput.dirty(e.name),
                      attachment: Optional(e.file),
                    ),
                  )
                  .toList(),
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

  void addDocument() {
    final documents = [...state.documents, const ShipmentDocumentForm()];
    emit(state.copyWith(documents: documents));
  }

  void removeDocument(int index) {
    final documents = [...state.documents];
    documents.removeAt(index);
    emit(state.copyWith(documents: documents));
  }

  void onDocumentNameChanged(int index, String value) {
    final documents = [...state.documents];
    documents[index] = documents[index].copyWith(nameInput: ShipmentDocumentNameInput.dirty(value));
    emit(state.copyWith(documents: documents));
  }

  void onDocumentAttachmentRemoved(int index) {
    final documents = [...state.documents];
    documents[index] = documents[index].copyWith(
      attachmentFile: const Optional.empty(),
      attachment: const Optional.empty(),
    );
    emit(state.copyWith(documents: documents));
  }

  Future<void> onDocumentAttachmentSelect(int index) async {
    final result = await FilePicker.platform.pickFiles(
      withData: true,
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
    );
    if (result != null && result.files.isNotEmpty) {
      final documents = [...state.documents];
      documents[index] = documents[index].copyWith(
        attachmentFile: Optional(result.files.first.xFile),
        attachment: const Optional.empty(),
      );
      emit(state.copyWith(documents: documents));
    }
  }

  Future<void> save() async {
    if (state.isNotValid) return;

    try {
      emit(state.copyWith(status: const ProgressStatus.processing()));
      final result = await processRequest(
        () => shipmentRepository.updateShipment(
          id: id,
          shipmentType: state.typeInput.value!,
          company: state.companyInput.value!,
          datetime: state.dateTimeInput.value!.toUtc().toIso8601String(),
          completed: state.completed,
          completeDatetime: state.completeDateTimeInput.value?.toUtc().toIso8601String(),
          vehicles: state.vehicles.map((e) => (id: null, vehicle: e.id)).toList(growable: false),
          documents: state.documents
              .map(
                (e) => (
                  id: e.id,
                  name: e.nameInput.value,
                  fileId: e.attachment.value?.id,
                  file: e.attachmentFile.value,
                ),
              )
              .toList(growable: false),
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
    }
  }
}
