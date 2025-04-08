import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';

import 'manage_shipment_type_state.dart';

final class ManageShipmentTypeCubit extends BaseCubit<ManageShipmentTypeState> {
  ManageShipmentTypeCubit({
    this.id,
    this.data,
    required LoadingHandler loadingHandler,
    required this.shipmentRepository,
  }) : _loadingHandler = loadingHandler,
       super(
         ManageShipmentTypeState(
           isEdit: id != null,
           englishNameInput:
               data == null ? const ShipmentTypeNameInput.pure() : ShipmentTypeNameInput.dirty(data.name.en),
           russianNameInput:
               data == null ? const ShipmentTypeNameInput.pure() : ShipmentTypeNameInput.dirty(data.name.ru),
           initialStatusInput:
               data == null ? const ShipmentTypeStatusInput.pure() : ShipmentTypeStatusInput.dirty(data.initialStatus),
           completeStatusInput:
               data == null ? const ShipmentTypeStatusInput.pure() : ShipmentTypeStatusInput.dirty(data.completeStatus),
           icon: Optional(data?.icon),
         ),
       );

  final int? id;
  final ShipmentTypeData? data;
  final LoadingHandler _loadingHandler;
  @protected
  final ShipmentRepository shipmentRepository;

  Future<void> fetchFormData() async {
    final result = await processRequest(
      () => shipmentRepository.getShipmentTypeFormData(id),
      loadingHandler: (loading) => emit(state.copyWith(formData: state.formData.copyWith(loading: loading))),
      errorHandler: (error, stackTrace) => emit(state.copyWith(formData: state.formData.copyWith(error: error))),
    );
    if (result != null) {
      emit(state.copyWith(formData: DataState(data: result)));
    }
  }

  void onEnglishNameChanged(String value) {
    emit(state.copyWith(englishNameInput: ShipmentTypeNameInput.dirty(value)));
  }

  void onRussianNameChanged(String value) {
    emit(state.copyWith(russianNameInput: ShipmentTypeNameInput.dirty(value)));
  }

  void onInitialStatusChanged(int? value) {
    emit(state.copyWith(initialStatusInput: ShipmentTypeStatusInput.dirty(value)));
  }

  void onCompleteStatusChanged(int? value) {
    emit(state.copyWith(completeStatusInput: ShipmentTypeStatusInput.dirty(value)));
  }

  Future<void> onSelectIcon() async {
    final result = await FilePicker.platform.pickFiles(
      withData: true,
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
    );
    if (result != null && result.files.isNotEmpty) {
      emit(state.copyWith(iconFile: Optional(result.files.first.xFile)));
    }
  }

  void onRemoveIcon() {
    emit(state.copyWith(iconFile: const Optional.empty(), icon: const Optional.empty()));
  }

  Future<void> save() async {
    if (state.isNotValid) return;

    try {
      emit(state.copyWith(status: const ProgressStatus.processing()));
      final result = await processRequest(
        () => shipmentRepository.createUpdateShipmentType(
          id: id,
          name: LocalizedValue(en: state.englishNameInput.value, ru: state.russianNameInput.value),
          icon: state.iconFile.value,
          initialStatus: state.initialStatusInput.value,
          completeStatus: state.completeStatusInput.value,
          iconId: state.icon.value?.id,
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
