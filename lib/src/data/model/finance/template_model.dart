import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';

part 'template_model.g.dart';

@JsonSerializable()
class FinanceInvoiceTemplateList extends Equatable {
  const FinanceInvoiceTemplateList({required this.page, this.results = const []});

  final PageMetadata page;
  final List<FinanceInvoiceTemplateData> results;

  factory FinanceInvoiceTemplateList.fromJson(Map<String, dynamic> json) => _$FinanceInvoiceTemplateListFromJson(json);

  Map<String, dynamic> toJson() => _$FinanceInvoiceTemplateListToJson(this);

  @override
  List<Object?> get props => [page, results];
}

@JsonSerializable()
final class FinanceInvoiceTemplateData extends BaseEntity {
  FinanceInvoiceTemplateData({required super.id, required this.name, this.items = const []});

  final String name;
  final List<FinanceTemplateItem> items;

  factory FinanceInvoiceTemplateData.fromJson(Map<String, dynamic> json) => _$FinanceInvoiceTemplateDataFromJson(json);

  Map<String, dynamic> toJson() => _$FinanceInvoiceTemplateDataToJson(this);

  @override
  List<Object?> get props => [id, name, items];
}

@JsonSerializable()
final class FinanceTemplateItem extends BaseEntity {
  FinanceTemplateItem({required super.id, required this.description});

  final String description;

  factory FinanceTemplateItem.fromJson(Map<String, dynamic> json) => _$FinanceTemplateItemFromJson(json);

  Map<String, dynamic> toJson() => _$FinanceTemplateItemToJson(this);

  @override
  List<Object?> get props => [id, description];
}

@JsonSerializable()
class PartialFinanceTemplateItem extends Equatable {
  const PartialFinanceTemplateItem({required this.id, required this.description});

  final int? id;
  final String description;

  factory PartialFinanceTemplateItem.fromJson(Map<String, dynamic> json) => _$PartialFinanceTemplateItemFromJson(json);

  Map<String, dynamic> toJson() => _$PartialFinanceTemplateItemToJson(this);

  @override
  List<Object?> get props => [id, description];
}
