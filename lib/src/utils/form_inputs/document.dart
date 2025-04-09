import 'package:cross_file/cross_file.dart';
import 'package:equatable/equatable.dart';
import 'package:formz/formz.dart';
import 'package:melegush/src/core/base/optional.dart';
import 'package:melegush/src/data/data.dart';

class DocumentForm extends Equatable with FormzMixin {
  const DocumentForm({
    this.id,
    this.nameInput = const DocumentNameInput.pure(),
    this.attachmentFile = const Optional.empty(),
    this.attachment = const Optional.empty(),
  });

  final int? id;
  final DocumentNameInput nameInput;
  final Optional<XFile> attachmentFile;
  final Optional<FileAttachment> attachment;

  @override
  List<Object?> get props => [id, nameInput, attachmentFile, attachment];

  @override
  List<FormzInput<Object?, Object?>> get inputs => [nameInput];

  @override
  bool get isValid => super.isValid && (attachmentFile.value != null || attachment.value != null);

  DocumentForm copyWith({
    DocumentNameInput? nameInput,
    Optional<XFile>? attachmentFile,
    Optional<FileAttachment>? attachment,
  }) {
    return DocumentForm(
      id: id,
      nameInput: nameInput ?? this.nameInput,
      attachmentFile: attachmentFile ?? this.attachmentFile,
      attachment: attachment ?? this.attachment,
    );
  }
}

enum DocumentNameInputError { required }

class DocumentNameInput extends FormzInput<String, DocumentNameInputError> {
  const DocumentNameInput.pure() : super.pure('');

  const DocumentNameInput.dirty(super.value) : super.dirty();

  @override
  DocumentNameInputError? validator(String value) {
    if (value.trim().isEmpty) return DocumentNameInputError.required;
    return null;
  }
}
