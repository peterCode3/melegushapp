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
    this.attachmentFile = const Optional.empty(),
    this.attachment = const Optional.empty(),
    this.status = const ProgressStatus.initial(),
  });

  final bool isEdit;
  final LogisticDeliveryStatusNameInput englishNameInput;
  final LogisticDeliveryStatusNameInput russianNameInput;
  final Optional<XFile> attachmentFile;
  final Optional<FileAttachment> attachment;
  final ProgressStatus<LogisticDeliveryStatusData> status;

  @override
  List<Object?> get props => [isEdit, englishNameInput, russianNameInput, attachmentFile, attachment, status];

  @override
  List<FormzInput<Object?, Object?>> get inputs => [englishNameInput, russianNameInput];

  ManageLogisticDeliveryStatusState copyWith({
    LogisticDeliveryStatusNameInput? englishNameInput,
    LogisticDeliveryStatusNameInput? russianNameInput,
    Optional<XFile>? attachmentFile,
    Optional<FileAttachment>? attachment,
    ProgressStatus<LogisticDeliveryStatusData>? status,
  }) {
    return ManageLogisticDeliveryStatusState(
      isEdit: isEdit,
      englishNameInput: englishNameInput ?? this.englishNameInput,
      russianNameInput: russianNameInput ?? this.russianNameInput,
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
