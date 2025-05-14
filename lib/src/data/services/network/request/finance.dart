import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:melegush/src/core/base/base_entity.dart';
import 'package:melegush/src/data/data.dart';

part 'finance.g.dart';

@JsonSerializable()
final class FinanceCustomerInvoiceListRequest extends Equatable {
  const FinanceCustomerInvoiceListRequest({
    required this.page,
    required this.pageSize,
    this.search,
    this.status,
    this.customer,
    this.dateStart,
    this.dateEnd,
  });

  factory FinanceCustomerInvoiceListRequest.fromJson(Map<String, dynamic> json) =>
      _$FinanceCustomerInvoiceListRequestFromJson(json);

  final int page;
  final int pageSize;
  final String? search;
  final String? status;
  final String? customer;
  @dateFieldNullable
  final DateTime? dateStart;
  @dateFieldNullable
  final DateTime? dateEnd;

  @override
  List<Object?> get props => [page, pageSize, search, status, customer, dateStart, dateEnd];

  Map<String, dynamic> toJson() => _$FinanceCustomerInvoiceListRequestToJson(this);
}

@JsonSerializable()
final class FinanceMyInvoiceListRequest extends Equatable {
  const FinanceMyInvoiceListRequest({
    required this.page,
    required this.pageSize,
    this.search,
    this.status,
    this.dateStart,
    this.dateEnd,
  });

  factory FinanceMyInvoiceListRequest.fromJson(Map<String, dynamic> json) =>
      _$FinanceMyInvoiceListRequestFromJson(json);

  final int page;
  final int pageSize;
  final String? search;
  final String? status;
  @dateFieldNullable
  final DateTime? dateStart;
  @dateFieldNullable
  final DateTime? dateEnd;

  @override
  List<Object?> get props => [page, pageSize, search, status, dateStart, dateEnd];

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

@JsonSerializable()
class CreateUpdateFinanceInvoiceRequestData extends Equatable {
  const CreateUpdateFinanceInvoiceRequestData({
    required this.datetime,
    required this.customer,
    required this.name,
    required this.id,
    required this.template,
    required this.data,
    required this.items,
    required this.payments,
  });

  final int? id;
  final String name;
  final int customer;
  final String datetime;
  final String? template;
  final FinanceInvoiceExtraData? data;
  final List<PartialFinanceInvoiceItem>? items;
  final List<PartialFinanceInvoiceItem>? payments;

  factory CreateUpdateFinanceInvoiceRequestData.fromJson(Map<String, dynamic> json) =>
      _$CreateUpdateFinanceInvoiceRequestDataFromJson(json);

  Map<String, dynamic> toJson() => _$CreateUpdateFinanceInvoiceRequestDataToJson(this);

  @override
  List<Object?> get props => [datetime, customer, name, id, template, data, items, payments];
}

@JsonSerializable()
final class FinanceStatusWiseInvoiceListRequest extends Equatable {
  const FinanceStatusWiseInvoiceListRequest({
    required this.page,
    required this.pageSize,
    required this.status,
    this.search,
  });

  factory FinanceStatusWiseInvoiceListRequest.fromJson(Map<String, dynamic> json) =>
      _$FinanceStatusWiseInvoiceListRequestFromJson(json);

  final int page;
  final int pageSize;
  final InvoiceStatus status;
  final String? search;

  @override
  List<Object?> get props => [page, pageSize, search, status];

  Map<String, dynamic> toJson() => _$FinanceStatusWiseInvoiceListRequestToJson(this);
}
