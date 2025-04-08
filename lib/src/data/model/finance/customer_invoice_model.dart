import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:melegush/src/data/data.dart';

part 'customer_invoice_model.g.dart';

@JsonSerializable()
class FinanceCustomerInvoiceList extends Equatable {
  const FinanceCustomerInvoiceList({required this.page, required this.results});

  final PageMetadata? page;
  final List<FinanceCustomerInvoiceData>? results;

  factory FinanceCustomerInvoiceList.fromJson(Map<String, dynamic> json) => _$FinanceCustomerInvoiceListFromJson(json);

  Map<String, dynamic> toJson() => _$FinanceCustomerInvoiceListToJson(this);

  @override
  List<Object?> get props => [page, results];
}

@JsonSerializable()
class FinanceCustomerInvoiceData extends Equatable {
  const FinanceCustomerInvoiceData({
    required this.id,
    required this.name,
    required this.template,
    required this.customer,
    required this.datetime,
    required this.totalAmountInDefault,
    required this.paidInDefault,
    required this.balance,
    required this.currency,
    required this.status,
    required this.items,
    required this.payments,
  });

  final int id;
  final String name;
  final String template;
  final Customer? customer;
  final DateTime? datetime;

  @JsonKey(name: 'total_amount_in_default')
  final String totalAmountInDefault;

  @JsonKey(name: 'paid_in_default')
  final String paidInDefault;
  final int balance;
  final Currency? currency;
  final String status;
  final List<Item>? items;
  final List<Item>? payments;

  factory FinanceCustomerInvoiceData.fromJson(Map<String, dynamic> json) => _$FinanceCustomerInvoiceDataFromJson(json);

  Map<String, dynamic> toJson() => _$FinanceCustomerInvoiceDataToJson(this);

  @override
  List<Object?> get props => [
    id,
    name,
    template,
    customer,
    datetime,
    totalAmountInDefault,
    paidInDefault,
    balance,
    currency,
    status,
    items,
    payments,
  ];
}

@JsonSerializable()
class Currency extends Equatable {
  const Currency({required this.id, required this.name, required this.code, required this.icon});

  final int id;
  final String name;
  final String code;
  final dynamic icon;

  factory Currency.fromJson(Map<String, dynamic> json) => _$CurrencyFromJson(json);

  Map<String, dynamic> toJson() => _$CurrencyToJson(this);

  @override
  List<Object?> get props => [id, name, code, icon];
}

@JsonSerializable()
class Customer extends Equatable {
  const Customer({required this.id, required this.firstName, required this.lastName, required this.fullName});

  final int id;

  @JsonKey(name: 'first_name')
  final String firstName;

  @JsonKey(name: 'last_name')
  final String lastName;

  @JsonKey(name: 'full_name')
  final String fullName;

  factory Customer.fromJson(Map<String, dynamic> json) => _$CustomerFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerToJson(this);

  @override
  List<Object?> get props => [id, firstName, lastName, fullName];
}

@JsonSerializable()
class Item extends Equatable {
  const Item({
    required this.id,
    required this.invoice,
    required this.description,
    required this.currency,
    required this.exchangeRate,
    required this.amountInCurrency,
    required this.amountInDefault,
    required this.datetime,
  });

  final int id;
  final int invoice;
  final String description;
  final String currency;

  @JsonKey(name: 'exchange_rate')
  final String exchangeRate;

  @JsonKey(name: 'amount_in_currency')
  final String amountInCurrency;

  @JsonKey(name: 'amount_in_default')
  final String amountInDefault;
  final DateTime? datetime;

  factory Item.fromJson(Map<String, dynamic> json) => _$ItemFromJson(json);

  Map<String, dynamic> toJson() => _$ItemToJson(this);

  @override
  List<Object?> get props => [
    id,
    invoice,
    description,
    currency,
    exchangeRate,
    amountInCurrency,
    amountInDefault,
    datetime,
  ];
}
