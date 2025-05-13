import 'package:cross_file/cross_file.dart';
import 'package:equatable/equatable.dart';
import 'package:formz/formz.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';

class ManageLogisticDeliveryStatusState extends Equatable with FormzMixin {
  const ManageLogisticDeliveryStatusState({
    required this.isEdit,
    this.englishNameInput = const LogisticDeliveryStatusNameInput.pure(),
    this.russianNameInput = const LogisticDeliveryStatusNameInput.pure(),
    this.statusTypeInput = const LogisticDeliveryStatusTypeInput.pure(),
    this.attachmentFile = const Optional.empty(),
    this.attachment = const Optional.empty(),
    this.status = const ProgressStatus.initial(),
  });

  final bool isEdit;
  final LogisticDeliveryStatusNameInput englishNameInput;
  final LogisticDeliveryStatusNameInput russianNameInput;
  final LogisticDeliveryStatusTypeInput statusTypeInput;
  final Optional<XFile> attachmentFile;
  final Optional<FileAttachment> attachment;
  final ProgressStatus<LogisticDeliveryStatusData> status;

  @override
  List<Object?> get props =>
      [isEdit, englishNameInput, russianNameInput, statusTypeInput, attachmentFile, attachment, status];

  @override
  List<FormzInput<Object?, Object?>> get inputs => [englishNameInput, russianNameInput, statusTypeInput];

  ManageLogisticDeliveryStatusState copyWith({
    LogisticDeliveryStatusNameInput? englishNameInput,
    LogisticDeliveryStatusNameInput? russianNameInput,
    LogisticDeliveryStatusTypeInput? statusTypeInput,
    Optional<XFile>? attachmentFile,
    Optional<FileAttachment>? attachment,
    ProgressStatus<LogisticDeliveryStatusData>? status,
  }) {
    return ManageLogisticDeliveryStatusState(
      isEdit: isEdit,
      englishNameInput: englishNameInput ?? this.englishNameInput,
      russianNameInput: russianNameInput ?? this.russianNameInput,
      statusTypeInput: statusTypeInput ?? this.statusTypeInput,
      attachmentFile: attachmentFile ?? this.attachmentFile,
      attachment: attachment ?? this.attachment,
      status: status ?? this.status,
    );
  }
}

enum LogisticDeliveryStatusNameInputError { required }

class LogisticDeliveryStatusNameInput extends FormzInput<String, LogisticDeliveryStatusNameInputError> {
  const LogisticDeliveryStatusNameInput.pure() : super.pure('');

  const LogisticDeliveryStatusNameInput.dirty(super.value) : super.dirty();

  @override
  LogisticDeliveryStatusNameInputError? validator(String value) {
    if (value.trim().isEmpty) return LogisticDeliveryStatusNameInputError.required;
    return null;
  }
}

enum LogisticDeliveryStatusTypeInputError { required }

class LogisticDeliveryStatusTypeInput extends FormzInput<String?, LogisticDeliveryStatusTypeInputError> {
  const LogisticDeliveryStatusTypeInput.pure() : super.pure(null);

  const LogisticDeliveryStatusTypeInput.dirty(super.value) : super.dirty();

  @override
  LogisticDeliveryStatusTypeInputError? validator(String? value) {
    if (value == null) return LogisticDeliveryStatusTypeInputError.required;
    return null;
  }
}
