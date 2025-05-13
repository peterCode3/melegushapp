import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';

import 'manage_delivery_status_state.dart';

final class ManageLogisticDeliveryStatusCubit extends BaseCubit<ManageLogisticDeliveryStatusState> {
  ManageLogisticDeliveryStatusCubit({
    this.id,
    this.data,
    required LoadingHandler loadingHandler,
    required this.logisticRepository,
  }) : _loadingHandler = loadingHandler,

       super(
         ManageLogisticDeliveryStatusState(
           isEdit: id != null,
           englishNameInput:
               data == null
                   ? const LogisticDeliveryStatusNameInput.pure()
                   : LogisticDeliveryStatusNameInput.dirty(data.name.en),
           russianNameInput:
               data == null
                   ? const LogisticDeliveryStatusNameInput.pure()
                   : LogisticDeliveryStatusNameInput.dirty(data.name.ru),
           statusTypeInput:
               data == null
                   ? const LogisticDeliveryStatusTypeInput.pure()
                   : LogisticDeliveryStatusTypeInput.dirty(data.statusType),
           attachment: Optional(data?.icon),
         ),
       );

  final int? id;
  final LogisticDeliveryStatusData? data;
  final LoadingHandler _loadingHandler;
  @protected
  final LogisticRepository logisticRepository;

  void onEnglishNameChanged(String value) {
    emit(state.copyWith(englishNameInput: LogisticDeliveryStatusNameInput.dirty(value)));
  }

  void onRussianNameChanged(String value) {
    emit(state.copyWith(russianNameInput: LogisticDeliveryStatusNameInput.dirty(value)));
  }

  void onStatusTypeChanged(String? value) {
    emit(state.copyWith(statusTypeInput: LogisticDeliveryStatusTypeInput.dirty(value)));
  }

  Future<void> onSelectAttachment() async {
    final result = await FilePicker.platform.pickFiles(
      withData: true,
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'svg'],
    );
    if (result != null && result.files.isNotEmpty) {
      emit(state.copyWith(attachmentFile: Optional(result.files.first.xFile)));
    }
  }

  void onRemoveAttachment() {
    emit(state.copyWith(attachmentFile: const Optional.empty(), attachment: const Optional.empty()));
  }

  Future<void> save() async {
    if (state.isNotValid) return;

    try {
      emit(state.copyWith(status: const ProgressStatus.processing()));
      final result = await processRequest(
        () => logisticRepository.createUpdateDeliveryStatus(
          id: id,
          name: LocalizedValue(en: state.englishNameInput.value.trim(), ru: state.russianNameInput.value.trim()),
          icon: state.attachmentFile.value,
          iconId: state.attachment.value?.id,
          statusType: state.statusTypeInput.value!,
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
