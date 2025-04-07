import 'package:flutter/foundation.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/data/model/logistic/photo_category_model.dart';

import 'manage_photo_category_state.dart';

final class ManageLogisticPhotoCategoryCubit extends BaseCubit<ManageLogisticPhotoCategoryState> {
  ManageLogisticPhotoCategoryCubit({
    this.id,
    this.data,
    required LoadingHandler loadingHandler,
    required this.logisticRepository,
  }) : _loadingHandler = loadingHandler,

       super(
         ManageLogisticPhotoCategoryState(
           isEdit: id != null,
           englishNameInput:
               data == null
                   ? const LogisticPhotoCategoryNameInput.pure()
                   : LogisticPhotoCategoryNameInput.dirty(data.name.en),
           russianNameInput:
               data == null
                   ? const LogisticPhotoCategoryNameInput.pure()
                   : LogisticPhotoCategoryNameInput.dirty(data.name.ru),
         ),
       );

  final int? id;
  final LogisticPhotoCategoryData? data;
  final LoadingHandler _loadingHandler;
  @protected
  final LogisticRepository logisticRepository;

  void onEnglishNameChanged(String value) {
    emit(state.copyWith(englishNameInput: LogisticPhotoCategoryNameInput.dirty(value)));
  }

  void onRussianNameChanged(String value) {
    emit(state.copyWith(russianNameInput: LogisticPhotoCategoryNameInput.dirty(value)));
  }

  Future<void> save() async {
    if (state.isNotValid) return;

    try {
      emit(state.copyWith(status: const ProgressStatus.processing()));
      final result = await processRequest(
        () => logisticRepository.createUpdatePhotoCategory(
          id: id,
          name: LocalizedValue(en: state.englishNameInput.value, ru: state.russianNameInput.value),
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
