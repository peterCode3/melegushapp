import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:melegush/src/data/data.dart';

part 'finance.g.dart';

@JsonSerializable()
final class FinanceCustomerInvoiceListRequest extends Equatable {
  const FinanceCustomerInvoiceListRequest({required this.page, required this.pageSize, this.search});

  factory FinanceCustomerInvoiceListRequest.fromJson(Map<String, dynamic> json) =>
      _$FinanceCustomerInvoiceListRequestFromJson(json);

  final int page;
  final int pageSize;
  final String? search;

  @override
  List<Object?> get props => [page, pageSize, search];

  Map<String, dynamic> toJson() => _$FinanceCustomerInvoiceListRequestToJson(this);
}

@JsonSerializable()
final class FinanceMyInvoiceListRequest extends Equatable {
  const FinanceMyInvoiceListRequest({required this.page, required this.pageSize, this.search});

  factory FinanceMyInvoiceListRequest.fromJson(Map<String, dynamic> json) =>
      _$FinanceMyInvoiceListRequestFromJson(json);

  final int page;
  final int pageSize;
  final String? search;

  @override
  List<Object?> get props => [page, pageSize, search];

  Map<String, dynamic> toJson() => _$FinanceMyInvoiceListRequestToJson(this);
}

@JsonSerializable()
final class FinanceTemplateListRequest extends Equatable {
  const FinanceTemplateListRequest({required this.page, required this.pageSize, this.search});

  factory FinanceTemplateListRequest.fromJson(Map<String, dynamic> json) => _$FinanceTemplateListRequestFromJson(json);

  final int page;
  final int pageSize;
  final String? search;

  @override
  List<Object?> get props => [page, pageSize, search];

  Map<String, dynamic> toJson() => _$FinanceTemplateListRequestToJson(this);
}

@JsonSerializable()
class CreateUpdateInvoiceTemplateRequestData extends Equatable {
  const CreateUpdateInvoiceTemplateRequestData({
    required this.id,
    required this.datetime,
    required this.name,
    required this.items,
  });

  final int? id;
  final String datetime;
  final String name;
  final List<PartialFinanceTemplateItem>? items;

  factory CreateUpdateInvoiceTemplateRequestData.fromJson(Map<String, dynamic> json) =>
      _$CreateUpdateInvoiceTemplateRequestDataFromJson(json);

  Map<String, dynamic> toJson() => _$CreateUpdateInvoiceTemplateRequestDataToJson(this);

  @override
  List<Object?> get props => [id, datetime, name, items];
}
