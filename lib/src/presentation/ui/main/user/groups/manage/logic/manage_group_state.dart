import 'package:equatable/equatable.dart';
import 'package:formz/formz.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';

class ManageGroupState extends Equatable with FormzMixin {
  const ManageGroupState({
    required this.isEdit,
    this.titleInput = const GroupTitleInput.pure(),
    this.nameInput = const GroupNameInput.pure(),
    this.status = const ProgressStatus.initial(),
  });

  final bool isEdit;
  final GroupTitleInput titleInput;
  final GroupNameInput nameInput;
  final ProgressStatus<GroupData> status;

  @override
  List<Object?> get props => [isEdit, titleInput, nameInput, status];

  @override
  List<FormzInput<Object, Object>> get inputs => [titleInput, nameInput];

  ManageGroupState copyWith({
    GroupTitleInput? titleInput,
    GroupNameInput? nameInput,
    ProgressStatus<GroupData>? status,
  }) {
    return ManageGroupState(
      isEdit: isEdit,
      titleInput: titleInput ?? this.titleInput,
      nameInput: nameInput ?? this.nameInput,
      status: status ?? this.status,
    );
  }
}

enum GroupTitleInputError { required }

class GroupTitleInput extends FormzInput<String, GroupTitleInputError> {
  const GroupTitleInput.pure() : super.pure('');

  const GroupTitleInput.dirty(super.value) : super.dirty();

  @override
  GroupTitleInputError? validator(String value) {
    if (value.trim().isEmpty) return GroupTitleInputError.required;
    return null;
  }
}

enum GroupNameInputError { required }

class GroupNameInput extends FormzInput<String, GroupNameInputError> {
  const GroupNameInput.pure() : super.pure('');

  const GroupNameInput.dirty(super.value) : super.dirty();

  @override
  GroupNameInputError? validator(String value) {
    if (value.trim().isEmpty) return GroupNameInputError.required;
    return null;
  }
}
