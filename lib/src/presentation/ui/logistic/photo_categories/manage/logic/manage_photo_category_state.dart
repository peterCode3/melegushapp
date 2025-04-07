import 'package:equatable/equatable.dart';
import 'package:formz/formz.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/model/logistic/photo_category_model.dart';

class ManageLogisticPhotoCategoryState extends Equatable with FormzMixin {
  const ManageLogisticPhotoCategoryState({
    required this.isEdit,
    this.englishNameInput = const LogisticPhotoCategoryNameInput.pure(),
    this.russianNameInput = const LogisticPhotoCategoryNameInput.pure(),
    this.status = const ProgressStatus.initial(),
  });

  final bool isEdit;
  final LogisticPhotoCategoryNameInput englishNameInput;
  final LogisticPhotoCategoryNameInput russianNameInput;
  final ProgressStatus<LogisticPhotoCategoryData> status;

  @override
  List<Object?> get props => [isEdit, englishNameInput, russianNameInput, status];

  @override
  List<FormzInput<Object?, Object?>> get inputs => [englishNameInput, russianNameInput];

  ManageLogisticPhotoCategoryState copyWith({
    LogisticPhotoCategoryNameInput? englishNameInput,
    LogisticPhotoCategoryNameInput? russianNameInput,
    ProgressStatus<LogisticPhotoCategoryData>? status,
  }) {
    return ManageLogisticPhotoCategoryState(
      isEdit: isEdit,
      englishNameInput: englishNameInput ?? this.englishNameInput,
      russianNameInput: russianNameInput ?? this.russianNameInput,
      status: status ?? this.status,
    );
  }
}

enum LogisticPhotoCategoryNameInputError { required }

class LogisticPhotoCategoryNameInput extends FormzInput<String, LogisticPhotoCategoryNameInputError> {
  const LogisticPhotoCategoryNameInput.pure() : super.pure('');

  const LogisticPhotoCategoryNameInput.dirty(super.value) : super.dirty();

  @override
  LogisticPhotoCategoryNameInputError? validator(String value) {
    if (value.trim().isEmpty) return LogisticPhotoCategoryNameInputError.required;
    return null;
  }
}
