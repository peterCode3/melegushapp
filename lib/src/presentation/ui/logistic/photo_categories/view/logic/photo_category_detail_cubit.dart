import 'package:flutter/foundation.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/data/model/logistic/photo_category_model.dart';

typedef PhotoCategoryState = DataState<LogisticPhotoCategoryData>;

final class PhotoCategoryCubit extends BaseCubit<PhotoCategoryState> {
  PhotoCategoryCubit({required this.id, required this.logisticRepository, LogisticPhotoCategoryData? photoCategoryData})
    : super(PhotoCategoryState(data: photoCategoryData));

  final int id;
  @protected
  final LogisticRepository logisticRepository;

  Future<void> fetch() async {
    final result = await processRequest(
      () => logisticRepository.getPhotoCategoriesData(id),
      loadingHandler: (loading) => emit(state.copyWith(loading: loading)),
      errorHandler: (error, stackTrace) => emit(state.copyWith(error: error)),
    );
    if (result != null) {
      emit(state.copyWith(data: result));
    }
  }
}
