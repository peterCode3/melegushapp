import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';

import 'manage_shipment_company_state.dart';

final class ManageShipmentCompanyCubit extends BaseCubit<ManageShipmentCompanyState> {
  ManageShipmentCompanyCubit({
    this.id,
    this.data,
    required LoadingHandler loadingHandler,
    required this.shipmentRepository,
  }) : _loadingHandler = loadingHandler,
       super(
         ManageShipmentCompanyState(
           isEdit: id != null,
           nameInput: data == null ? const ShipmentCompanyNameInput.pure() : ShipmentCompanyNameInput.dirty(data.name),
           icon: Optional(data?.icon),
         ),
       );

  final int? id;
  final ShipmentCompanyData? data;
  final LoadingHandler _loadingHandler;
  @protected
  final ShipmentRepository shipmentRepository;

  Future<void> fetchFormData() async {
    final result = await processRequest(
      () => shipmentRepository.getShipmentCompanyFormData(id),
      loadingHandler: (loading) => emit(state.copyWith(formData: state.formData.copyWith(loading: loading))),
      errorHandler: (error, stackTrace) => emit(state.copyWith(formData: state.formData.copyWith(error: error))),
    );
    if (result != null) {
      emit(state.copyWith(formData: DataState(data: result)));
      if (result.data != null) {
        final selectedShipmentTypes = result.data!.shipmentType;
        final shipmentTypes = <ShipmentTypeData>[];

        for (final element in selectedShipmentTypes) {
          final shipmentType = result.shipmentType.firstWhere((e) => e.id == element);
          shipmentTypes.add(shipmentType);
        }

        if (shipmentTypes.isNotEmpty) {
          emit(state.copyWith(typeInput: ShipmentTypeInput.dirty(shipmentTypes)));
        }
      }
    }
  }

  void onNameChanged(String value) {
    emit(state.copyWith(nameInput: ShipmentCompanyNameInput.dirty(value)));
  }

  void onTypeChanged(List<ShipmentTypeData> value) {
    emit(state.copyWith(typeInput: ShipmentTypeInput.dirty(value)));
  }

  void onTypeRemoved(int type) {
    final types = [...state.typeInput.value];
    types.removeWhere((element) => element.id == type);
    emit(state.copyWith(typeInput: ShipmentTypeInput.dirty(types)));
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
    if (state.isNotValid || (state.iconFile.value == null && state.icon.value == null)) return;

    try {
      emit(state.copyWith(status: const ProgressStatus.processing()));
      final result = await processRequest(
        () => shipmentRepository.createUpdateShipmentCompany(
          id: id,
          name: state.nameInput.value,
          shipmentType: state.typeInput.value.map((e) => e.id).toList(),
          icon: state.iconFile.value,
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
