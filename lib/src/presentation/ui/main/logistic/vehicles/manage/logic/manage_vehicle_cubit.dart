import 'dart:async';

import 'package:cross_file/cross_file.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart' hide XFile;
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/utils/utils.dart';

import 'manage_vehicle_state.dart';

final class ManageLogisticVehicleCubit extends BaseCubit<ManageLogisticVehicleState> {
  ManageLogisticVehicleCubit({
    this.id,
    this.data,
    required LoadingHandler loadingHandler,
    required PermissionHandler photosPermissionHandler,
    required this.logisticRepository,
  }) : _loadingHandler = loadingHandler,
       _photosPermissionHandler = photosPermissionHandler,
       super(ManageLogisticVehicleState(isEdit: id != null)) {
    Timer.run(fetchFormData);
  }

  final int? id;
  final LogisticVehicleData? data;
  final LoadingHandler _loadingHandler;
  final PermissionHandler _photosPermissionHandler;
  @protected
  final LogisticRepository logisticRepository;
  final ImagePicker _imagePicker = ImagePicker();

  Future<void> fetchFormData() async {
    final result = await processRequest(
      () => logisticRepository.getVehicleFormData(id),
      loadingHandler: _loadingHandler.handleLoading,
      errorHandler: (error, stackTrace) => emit(state.copyWith(formData: state.formData.copyWith(error: error))),
    );
    if (result != null) {
      ManageLogisticVehicleState updatedState = state.copyWith(formData: DataState(data: result));
      if (result.data != null) {
        final vehicleData = result.data!;
        updatedState = updatedState.copyWith(
          documents: vehicleData.documents
              .map(
                (e) => DocumentForm(id: e.id, nameInput: DocumentNameInput.dirty(e.name), attachment: Optional(e.file)),
              )
              .toList(growable: false),
          photos: vehicleData.photos
              .map((e) => VehiclePhotoForm(categoryId: e.category, id: e.id, attachment: e.file))
              .toList(growable: false),
          deliveryHistory: vehicleData.history
              .map(
                (e) => DeliveryHistoryForm(
                  id: e.id,
                  statusInput: DeliveryStatusInput.dirty(e.status),
                  dateTimeInput: DeliveryDateTimeInput.dirty(e.datetime),
                  exportDateInput: DeliveryDateInput.dirty(e.exportDate),
                  etaInput: DeliveryDateInput.dirty(e.eta),
                  bookingNumberInput: DeliveryBookingNumberInput.dirty(e.bookingNumber ?? ''),
                  loadingDateInput: DeliveryDateInput.dirty(e.loadingDate),
                ),
              )
              .toList(growable: false),
          titleForm: VehicleTitleForm(
            titleInput: VehicleTitleInput.dirty(vehicleData.title?.isTitle ?? false),
            typeInput: VehicleTitleTypeInput.dirty(vehicleData.title?.titleType),
            dateInput: VehicleTitleDateInput.dirty(vehicleData.title?.titleReceivedDate),
            numberInput: VehicleTitleNumberInput.dirty(vehicleData.title?.titleNo ?? ''),
            stateInput: VehicleTitleStateInput.dirty(vehicleData.title?.titleState ?? ''),
            amountInput: VehicleTitleAmountInput.dirty(vehicleData.title?.titleAmount ?? ''),
          ),
          characteristicsForm: VehicleCharacteristicsForm(
            manufactureYearInput: VehicleManufactureYearInput.dirty(vehicleData.characteristics?.year ?? ''),
            colorInput: VehicleColorInput.dirty(vehicleData.characteristics?.color ?? ''),
            lotIdInput: VehicleLotIdInput.dirty(vehicleData.characteristics?.lotId ?? ''),
            buyerIdInput: VehicleBuyerIdInput.dirty(vehicleData.characteristics?.buyerId ?? ''),
          ),
          manufacturerInput: VehicleManufacturerInput.dirty(vehicleData.manufacturer),
          modelInput: VehicleModelInput.dirty(vehicleData.model),
          vinInput: VehicleVinInput.dirty(vehicleData.vin),
          customerInput: VehicleCustomerInput.dirty(vehicleData.customer),
          destinationInput: VehicleDestinationInput.dirty(vehicleData.destination),
          containerNumberInput: VehicleContainerNumberInput.dirty(vehicleData.containerNo ?? ''),
          keys: vehicleData.isKey,
          hybrid: vehicleData.isHybrid,
        );
      }
      emit(updatedState);
    }
  }

  void onManufacturerChanged(String value) {
    emit(state.copyWith(manufacturerInput: VehicleManufacturerInput.dirty(value)));
  }

  void onModelChanged(String value) {
    emit(state.copyWith(modelInput: VehicleModelInput.dirty(value)));
  }

  void onVinChanged(String value) {
    emit(state.copyWith(vinInput: VehicleVinInput.dirty(value)));
  }

  void onCustomerChanged(int? value) {
    emit(state.copyWith(customerInput: VehicleCustomerInput.dirty(value)));
  }

  void onDestinationChanged(int? value) {
    emit(state.copyWith(destinationInput: VehicleDestinationInput.dirty(value)));
  }

  void onContainerNumberChanged(String value) {
    emit(state.copyWith(containerNumberInput: VehicleContainerNumberInput.dirty(value)));
  }

  void onKeysChanged(bool value) {
    emit(state.copyWith(keys: value));
  }

  void onHybridChanged(bool value) {
    emit(state.copyWith(hybrid: value));
  }

  void onManufactureYearChanged(String value) {
    emit(
      state.copyWith(
        characteristicsForm: state.characteristicsForm.copyWith(
          manufactureYearInput: VehicleManufactureYearInput.dirty(value),
        ),
      ),
    );
  }

  void onColorChanged(String value) {
    emit(
      state.copyWith(
        characteristicsForm: state.characteristicsForm.copyWith(colorInput: VehicleColorInput.dirty(value)),
      ),
    );
  }

  void onLotIdChanged(String value) {
    emit(
      state.copyWith(
        characteristicsForm: state.characteristicsForm.copyWith(lotIdInput: VehicleLotIdInput.dirty(value)),
      ),
    );
  }

  void onBuyerIdChanged(String value) {
    emit(
      state.copyWith(
        characteristicsForm: state.characteristicsForm.copyWith(buyerIdInput: VehicleBuyerIdInput.dirty(value)),
      ),
    );
  }

  void onTitleChanged(bool value) {
    emit(state.copyWith(titleForm: state.titleForm.copyWith(titleInput: VehicleTitleInput.dirty(value))));
  }

  void onTitleTypeChanged(String? value) {
    emit(state.copyWith(titleForm: state.titleForm.copyWith(typeInput: VehicleTitleTypeInput.dirty(value))));
  }

  void onTitleDateChanged(DateTime? value) {
    emit(state.copyWith(titleForm: state.titleForm.copyWith(dateInput: VehicleTitleDateInput.dirty(value))));
  }

  void onTitleNumberChanged(String value) {
    emit(state.copyWith(titleForm: state.titleForm.copyWith(numberInput: VehicleTitleNumberInput.dirty(value))));
  }

  void onTitleStateChanged(String value) {
    emit(state.copyWith(titleForm: state.titleForm.copyWith(stateInput: VehicleTitleStateInput.dirty(value))));
  }

  void onTitleAmountChanged(String value) {
    emit(state.copyWith(titleForm: state.titleForm.copyWith(amountInput: VehicleTitleAmountInput.dirty(value))));
  }

  void addDocument() {
    final documents = [...state.documents, const DocumentForm()];
    emit(state.copyWith(documents: documents));
  }

  void removeDocument(int index) {
    final documents = [...state.documents];
    documents.removeAt(index);
    emit(state.copyWith(documents: documents));
  }

  void onDocumentNameChanged(int index, String value) {
    final documents = [...state.documents];
    documents[index] = documents[index].copyWith(nameInput: DocumentNameInput.dirty(value));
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

  Future<void> selectPhotos(int categoryId) async {
    final permissionResult = await _photosPermissionHandler.resolvePermission();
    if (permissionResult) {
      XFile? file = await _imagePicker.pickImage(source: ImageSource.gallery, maxWidth: 1280, imageQuality: 75);
      if (file != null) {
        final photos = [...state.photos, VehiclePhotoForm(categoryId: categoryId, attachmentFile: file)];
        emit(state.copyWith(photos: photos));
      }
    }
  }

  Future<void> removePhotos(int index) async {
    final photos = [...state.photos];
    photos.removeAt(index);
    emit(state.copyWith(photos: photos));
  }

  void addDeliveryHistory() {
    final histories = [...state.deliveryHistory, const DeliveryHistoryForm()];
    emit(state.copyWith(deliveryHistory: histories));
  }

  void removeDeliveryHistory(int index) {
    final histories = [...state.deliveryHistory];
    histories.removeAt(index);
    emit(state.copyWith(deliveryHistory: histories));
  }

  void onDeliveryStatusChanged(int index, int? status) {
    final histories = [...state.deliveryHistory];
    histories[index] = histories[index].copyWith(statusInput: DeliveryStatusInput.dirty(status));
    emit(state.copyWith(deliveryHistory: histories));
  }

  void onDeliveryDateChanged(int index, DateTime? dateTime) {
    final histories = [...state.deliveryHistory];
    histories[index] = histories[index].copyWith(dateTimeInput: DeliveryDateTimeInput.dirty(dateTime));
    emit(state.copyWith(deliveryHistory: histories));
  }

  void onDeliveryExportDateChanged(int index, DateTime? dateTime) {
    final histories = [...state.deliveryHistory];
    histories[index] = histories[index].copyWith(exportDateInput: DeliveryDateInput.dirty(dateTime));
    emit(state.copyWith(deliveryHistory: histories));
  }

  void onDeliveryEtaDateChanged(int index, DateTime? dateTime) {
    final histories = [...state.deliveryHistory];
    histories[index] = histories[index].copyWith(etaInput: DeliveryDateInput.dirty(dateTime));
    emit(state.copyWith(deliveryHistory: histories));
  }

  void onDeliveryBookingNumberChanged(int index, String value) {
    final histories = [...state.deliveryHistory];
    histories[index] = histories[index].copyWith(bookingNumberInput: DeliveryBookingNumberInput.dirty(value));
    emit(state.copyWith(deliveryHistory: histories));
  }

  void onDeliveryLoadingDateChanged(int index, DateTime? dateTime) {
    final histories = [...state.deliveryHistory];
    histories[index] = histories[index].copyWith(loadingDateInput: DeliveryDateInput.dirty(dateTime));
    emit(state.copyWith(deliveryHistory: histories));
  }

  Future<void> save() async {
    if (state.isNotValid) return;

    try {
      emit(state.copyWith(status: const ProgressStatus.processing()));
      final result = await processRequest(
        () => logisticRepository.createUpdateVehicle(
          id: id,
          manufacturer: state.manufacturerInput.value,
          model: state.modelInput.value,
          vin: state.vinInput.value,
          customer: state.customerInput.value,
          destination: state.destinationInput.value,
          containerNo: state.containerNumberInput.value,
          isKey: state.keys,
          isHybrid: state.hybrid,
          characteristics: VehicleCharacteristics(
            year: state.characteristicsForm.manufactureYearInput.value,
            color: state.characteristicsForm.colorInput.value,
            lotId: state.characteristicsForm.lotIdInput.value,
            buyerId: state.characteristicsForm.buyerIdInput.value,
          ),
          title: PartialLogisticVehicleTitle(
            id: state.formData.data?.data?.title?.id,
            isTitle: state.titleForm.titleInput.value,
            titleType: state.titleForm.typeInput.value,
            titleReceivedDate: state.titleForm.dateInput.value,
            titleNo: state.titleForm.numberInput.value,
            titleState: state.titleForm.stateInput.value,
            titleAmount: state.titleForm.amountInput.value,
          ),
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
          photos: state.photos
              .map((e) => (id: e.id, categoryId: e.categoryId, fileId: e.attachment?.id, file: e.attachmentFile))
              .toList(growable: false),
          history: state.deliveryHistory
              .map(
                (e) => (
                  id: e.id,
                  date: e.dateTimeInput.value!,
                  status: e.statusInput.value!,
                  exportDate: e.exportDateInput.value,
                  eta: e.etaInput.value,
                  loadingDate: e.loadingDateInput.value,
                  bookingNumber: e.bookingNumberInput.value,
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
