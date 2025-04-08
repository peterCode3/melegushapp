import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';

import 'manage_vehicle_task_type_state.dart';

final class ManageShipmentVehicleTaskTypeCubit extends BaseCubit<ManageShipmentVehicleTaskTypeState> {
  ManageShipmentVehicleTaskTypeCubit({
    this.id,
    this.data,
    required LoadingHandler loadingHandler,
    required this.shipmentRepository,
  }) : _loadingHandler = loadingHandler,
       super(
         ManageShipmentVehicleTaskTypeState(
           isEdit: id != null,
           englishNameInput:
               data == null
                   ? const ShipmentVehicleTaskTypeNameInput.pure()
                   : ShipmentVehicleTaskTypeNameInput.dirty(data.name.en),
           russianNameInput:
               data == null
                   ? const ShipmentVehicleTaskTypeNameInput.pure()
                   : ShipmentVehicleTaskTypeNameInput.dirty(data.name.ru),
           icon: Optional(data?.icon),
         ),
       );

  final int? id;
  final VehicleTaskTypeData? data;
  final LoadingHandler _loadingHandler;
  @protected
  final ShipmentRepository shipmentRepository;

  Future<void> fetchFormData() async {
    final result = await processRequest(
      () => shipmentRepository.getVehicleTaskTypeFormData(id),
      loadingHandler: (loading) => emit(state.copyWith(formData: state.formData.copyWith(loading: loading))),
      errorHandler: (error, stackTrace) => emit(state.copyWith(formData: state.formData.copyWith(error: error))),
    );
    if (result != null) {
      emit(state.copyWith(formData: DataState(data: result)));
      if (result.data != null) {
        final assignedTo = result.data!.assignedTo;
        final customers = <CustomerData>[];

        for (final element in assignedTo) {
          final customer = result.employees.firstWhere((e) => e.id == element.id);
          customers.add(customer);
        }

        if (customers.isNotEmpty) {
          emit(state.copyWith(assignedToInput: ShipmentVehicleTaskAssignedToInput.dirty(customers)));
        }
      }
    }
  }

  void onEnglishNameChanged(String value) {
    emit(state.copyWith(englishNameInput: ShipmentVehicleTaskTypeNameInput.dirty(value)));
  }

  void onRussianNameChanged(String value) {
    emit(state.copyWith(russianNameInput: ShipmentVehicleTaskTypeNameInput.dirty(value)));
  }

  void onAssignedToChanged(List<CustomerData> value) {
    emit(state.copyWith(assignedToInput: ShipmentVehicleTaskAssignedToInput.dirty(value)));
  }

  void onAssignedToRemoved(int customerId) {
    final assignedTo = [...state.assignedToInput.value];
    assignedTo.removeWhere((element) => element.id == customerId);
    emit(state.copyWith(assignedToInput: ShipmentVehicleTaskAssignedToInput.dirty(assignedTo)));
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
        () => shipmentRepository.createUpdateVehicleTaskType(
          id: id,
          name: LocalizedValue(en: state.englishNameInput.value, ru: state.russianNameInput.value),
          icon: state.iconFile.value,
          assignedTo: state.assignedToInput.value.map((e) => e.id).toList(),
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
