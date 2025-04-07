import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';

import 'manage_destination_state.dart';

final class ManageLogisticDestinationCubit extends BaseCubit<ManageLogisticDestinationState> {
  ManageLogisticDestinationCubit({
    this.id,
    this.data,
    required LoadingHandler loadingHandler,
    required this.logisticRepository,
  }) : _loadingHandler = loadingHandler,

       super(
         ManageLogisticDestinationState(
           isEdit: id != null,
           englishCountryInput:
               data == null
                   ? const LogisticDestinationCountryInput.pure()
                   : LogisticDestinationCountryInput.dirty(data.country.en),
           russianCountryInput:
               data == null
                   ? const LogisticDestinationCountryInput.pure()
                   : LogisticDestinationCountryInput.dirty(data.country.ru),
           englishCityInput:
               data == null
                   ? const LogisticDestinationCityInput.pure()
                   : LogisticDestinationCityInput.dirty(data.city.en),
           russianCityInput:
               data == null
                   ? const LogisticDestinationCityInput.pure()
                   : LogisticDestinationCityInput.dirty(data.city.ru),
           attachment: Optional(data?.icon),
         ),
       );

  final int? id;
  final LogisticDestinationData? data;
  final LoadingHandler _loadingHandler;
  @protected
  final LogisticRepository logisticRepository;

  void onEnglishCountryChanged(String value) {
    emit(state.copyWith(englishCountryInput: LogisticDestinationCountryInput.dirty(value)));
  }

  void onRussianCountryChanged(String value) {
    emit(state.copyWith(russianCountryInput: LogisticDestinationCountryInput.dirty(value)));
  }

  void onEnglishCityChanged(String value) {
    emit(state.copyWith(englishCityInput: LogisticDestinationCityInput.dirty(value)));
  }

  void onRussianCityChanged(String value) {
    emit(state.copyWith(russianCityInput: LogisticDestinationCityInput.dirty(value)));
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
    if (state.isNotValid || (state.attachmentFile.value == null && state.attachment.value == null)) return;

    try {
      emit(state.copyWith(status: const ProgressStatus.processing()));
      final result = await processRequest(
        () => logisticRepository.createUpdateDestination(
          id: id,
          country: LocalizedValue(en: state.englishCountryInput.value.trim(), ru: state.russianCountryInput.value.trim()),
          city: LocalizedValue(en: state.englishCityInput.value.trim(), ru: state.russianCityInput.value.trim()),
          icon: state.attachmentFile.value,
          iconId: state.attachment.value?.id,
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
