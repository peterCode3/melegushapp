import 'package:cross_file/cross_file.dart';
import 'package:equatable/equatable.dart';
import 'package:formz/formz.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';

class ManageLogisticDestinationState extends Equatable with FormzMixin {
  const ManageLogisticDestinationState({
    required this.isEdit,
    this.englishCountryInput = const LogisticDestinationCountryInput.pure(),
    this.russianCountryInput = const LogisticDestinationCountryInput.pure(),
    this.englishCityInput = const LogisticDestinationCityInput.pure(),
    this.russianCityInput = const LogisticDestinationCityInput.pure(),
    this.attachmentFile = const Optional.empty(),
    this.attachment = const Optional.empty(),
    this.status = const ProgressStatus.initial(),
  });

  final bool isEdit;
  final LogisticDestinationCountryInput englishCountryInput;
  final LogisticDestinationCountryInput russianCountryInput;
  final LogisticDestinationCityInput englishCityInput;
  final LogisticDestinationCityInput russianCityInput;
  final Optional<XFile> attachmentFile;
  final Optional<FileAttachment> attachment;
  final ProgressStatus<LogisticDestinationData> status;

  @override
  List<Object?> get props => [
    isEdit,
    englishCountryInput,
    russianCountryInput,
    englishCityInput,
    russianCityInput,
    attachmentFile,
    attachment,
    status,
  ];

  @override
  List<FormzInput<Object?, Object?>> get inputs => [
    englishCountryInput,
    russianCountryInput,
    englishCityInput,
    russianCityInput,
  ];

  ManageLogisticDestinationState copyWith({
    LogisticDestinationCountryInput? englishCountryInput,
    LogisticDestinationCountryInput? russianCountryInput,
    LogisticDestinationCityInput? englishCityInput,
    LogisticDestinationCityInput? russianCityInput,
    Optional<XFile>? attachmentFile,
    Optional<FileAttachment>? attachment,
    ProgressStatus<LogisticDestinationData>? status,
  }) {
    return ManageLogisticDestinationState(
      isEdit: isEdit,
      englishCountryInput: englishCountryInput ?? this.englishCountryInput,
      russianCountryInput: russianCountryInput ?? this.russianCountryInput,
      englishCityInput: englishCityInput ?? this.englishCityInput,
      russianCityInput: russianCityInput ?? this.russianCityInput,
      attachmentFile: attachmentFile ?? this.attachmentFile,
      attachment: attachment ?? this.attachment,
      status: status ?? this.status,
    );
  }
}

enum LogisticDestinationCountryInputError { required }

class LogisticDestinationCountryInput extends FormzInput<String, LogisticDestinationCountryInputError> {
  const LogisticDestinationCountryInput.pure() : super.pure('');

  const LogisticDestinationCountryInput.dirty(super.value) : super.dirty();

  @override
  LogisticDestinationCountryInputError? validator(String value) {
    if (value.trim().isEmpty) return LogisticDestinationCountryInputError.required;
    return null;
  }
}

enum LogisticDestinationCityInputError { required }

class LogisticDestinationCityInput extends FormzInput<String, LogisticDestinationCityInputError> {
  const LogisticDestinationCityInput.pure() : super.pure('');

  const LogisticDestinationCityInput.dirty(super.value) : super.dirty();

  @override
  LogisticDestinationCityInputError? validator(String value) {
    if (value.trim().isEmpty) return LogisticDestinationCityInputError.required;
    return null;
  }
}
