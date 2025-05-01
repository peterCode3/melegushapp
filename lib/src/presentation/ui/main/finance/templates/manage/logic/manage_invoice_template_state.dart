import 'package:equatable/equatable.dart';
import 'package:formz/formz.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';

class ManageFinanceInvoiceTemplateState extends Equatable with FormzMixin {
  const ManageFinanceInvoiceTemplateState({
    required this.isEdit,
    this.nameInput = const TemplateNameInput.pure(),
    this.items = const [],
    this.status = const ProgressStatus.initial(),
  });

  final bool isEdit;
  final TemplateNameInput nameInput;
  final List<TemplateItemInputData> items;
  final ProgressStatus<FinanceInvoiceTemplateData> status;

  @override
  List<Object?> get props => [isEdit, nameInput, items, status];

  @override
  List<FormzInput<Object?, Object?>> get inputs => [nameInput, ...items.map((e) => e.itemNameInput)];

  ManageFinanceInvoiceTemplateState copyWith({
    TemplateNameInput? nameInput,
    List<TemplateItemInputData>? items,
    ProgressStatus<FinanceInvoiceTemplateData>? status,
  }) {
    return ManageFinanceInvoiceTemplateState(
      isEdit: isEdit,
      nameInput: nameInput ?? this.nameInput,
      items: items ?? this.items,
      status: status ?? this.status,
    );
  }
}

class TemplateItemInputData extends Equatable {
  const TemplateItemInputData({this.id, this.itemNameInput = const TemplateItemNameInput.pure()});

  final int? id;
  final TemplateItemNameInput itemNameInput;

  @override
  List<Object?> get props => [id, itemNameInput];

  TemplateItemInputData copyWith({int? id, TemplateItemNameInput? itemNameInput}) {
    return TemplateItemInputData(id: id ?? this.id, itemNameInput: itemNameInput ?? this.itemNameInput);
  }
}

enum TemplateNameInputError { required }

class TemplateNameInput extends FormzInput<String, TemplateNameInputError> {
  const TemplateNameInput.pure() : super.pure('');

  const TemplateNameInput.dirty(super.value) : super.dirty();

  @override
  TemplateNameInputError? validator(String value) {
    if (value.trim().isEmpty) return TemplateNameInputError.required;
    return null;
  }
}

enum TemplateItemNameInputError { required }

class TemplateItemNameInput extends FormzInput<String, TemplateItemNameInputError> {
  const TemplateItemNameInput.pure() : super.pure('');

  const TemplateItemNameInput.dirty(super.value) : super.dirty();

  @override
  TemplateItemNameInputError? validator(String value) {
    if (value.trim().isEmpty) return TemplateItemNameInputError.required;
    return null;
  }
}
