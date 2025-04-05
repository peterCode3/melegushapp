import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:melegush/src/core/base/base_entity.dart';

import 'common/file_attachment_model.dart';
import 'common/localization_model.dart';
import 'customer_model.dart';

part 'dashboard_model.g.dart';

@JsonSerializable()
class DashboardData extends Equatable {
  const DashboardData({
    required this.primaryCurrency,
    this.totalVehicles = 0,
    this.totalShipments = 0,
    this.totalCustomers = 0,
    required this.statusesWithVehicleCount,
    required this.usersByVehiclesCount,
    this.userFinances = const [],
    required this.vehiclesByDestination,
  });

  final PrimaryCurrency primaryCurrency;
  final int totalVehicles;
  final int totalShipments;
  final int totalCustomers;
  final StatusesWithVehicleCount statusesWithVehicleCount;
  final UsersByVehiclesCount usersByVehiclesCount;
  final List<CustomerFinance> userFinances;
  final VehiclesByDestination vehiclesByDestination;

  factory DashboardData.fromJson(Map<String, dynamic> json) => _$DashboardDataFromJson(json);

  Map<String, dynamic> toJson() => _$DashboardDataToJson(this);

  @override
  List<Object?> get props => [
    primaryCurrency,
    totalVehicles,
    totalShipments,
    totalCustomers,
    statusesWithVehicleCount,
    usersByVehiclesCount,
    userFinances,
    vehiclesByDestination,
  ];
}

@JsonSerializable()
final class PrimaryCurrency extends BaseEntity {
  const PrimaryCurrency({required super.id, required this.name, required this.code, required this.icon});

  final String name;
  final String code;
  final FileAttachment? icon;

  factory PrimaryCurrency.fromJson(Map<String, dynamic> json) => _$PrimaryCurrencyFromJson(json);

  Map<String, dynamic> toJson() => _$PrimaryCurrencyToJson(this);

  @override
  List<Object?> get props => [id, name, code, icon];
}

@JsonSerializable()
class StatusesWithVehicleCount extends Equatable {
  const StatusesWithVehicleCount({this.statuses = const [], this.emptyStatus = 0});

  final List<Status> statuses;
  final int emptyStatus;

  factory StatusesWithVehicleCount.fromJson(Map<String, dynamic> json) => _$StatusesWithVehicleCountFromJson(json);

  Map<String, dynamic> toJson() => _$StatusesWithVehicleCountToJson(this);

  @override
  List<Object?> get props => [statuses, emptyStatus];
}

@JsonSerializable()
base class Status extends BaseEntity {
  const Status({required super.id, required this.name, required this.icon, this.vehicleCount = 0});

  final LocalizedValue name;
  final FileAttachment? icon;
  final int vehicleCount;

  factory Status.fromJson(Map<String, dynamic> json) => _$StatusFromJson(json);

  Map<String, dynamic> toJson() => _$StatusToJson(this);

  @override
  List<Object?> get props => [id, name, icon, vehicleCount];
}

@JsonSerializable()
final class CustomerFinance extends BaseEntity {
  const CustomerFinance({
    required super.id,
    required this.firstName,
    required this.lastName,
    required this.fullName,
    required this.totalUnpaidInvoiceAmount,
    required this.totalPaidInvoiceAmount,
    required this.balance,
  });

  final String firstName;
  final String lastName;
  final String fullName;
  @JsonKey(fromJson: parseDouble)
  final double totalUnpaidInvoiceAmount;
  @JsonKey(fromJson: parseDouble)
  final double totalPaidInvoiceAmount;
  @JsonKey(fromJson: parseDouble)
  final double balance;

  factory CustomerFinance.fromJson(Map<String, dynamic> json) => _$CustomerFinanceFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerFinanceToJson(this);

  @override
  List<Object?> get props => [
    id,
    firstName,
    lastName,
    fullName,
    totalUnpaidInvoiceAmount,
    totalPaidInvoiceAmount,
    balance,
  ];
}

@JsonSerializable()
class UsersByVehiclesCount extends Equatable {
  const UsersByVehiclesCount({this.customers = const [], required this.unassociatedVehicles});

  final List<CustomerData> customers;
  final UnassociatedVehicles unassociatedVehicles;

  factory UsersByVehiclesCount.fromJson(Map<String, dynamic> json) => _$UsersByVehiclesCountFromJson(json);

  Map<String, dynamic> toJson() => _$UsersByVehiclesCountToJson(this);

  @override
  List<Object?> get props => [customers, unassociatedVehicles];
}

@JsonSerializable()
class VehiclesByDestination extends Equatable {
  const VehiclesByDestination({this.destinations = const [], required this.unassociatedVehicles});

  final List<Destination> destinations;
  final UnassociatedVehicles unassociatedVehicles;

  factory VehiclesByDestination.fromJson(Map<String, dynamic> json) => _$VehiclesByDestinationFromJson(json);

  Map<String, dynamic> toJson() => _$VehiclesByDestinationToJson(this);

  @override
  List<Object?> get props => [destinations, unassociatedVehicles];
}

@JsonSerializable()
class UnassociatedVehicles extends Equatable {
  const UnassociatedVehicles({this.total = 0, this.delivered = 0, this.notDelivered = 0});

  final int total;
  final int delivered;
  final int notDelivered;

  factory UnassociatedVehicles.fromJson(Map<String, dynamic> json) => _$UnassociatedVehiclesFromJson(json);

  Map<String, dynamic> toJson() => _$UnassociatedVehiclesToJson(this);

  @override
  List<Object?> get props => [total, delivered, notDelivered];
}

@JsonSerializable()
final class Destination extends BaseEntity {
  const Destination({
    required super.id,
    required this.country,
    required this.city,
    required this.icon,
    this.total = 0,
    this.delivered = 0,
    this.notDelivered = 0,
  });

  final LocalizedValue country;
  final LocalizedValue city;
  final FileAttachment? icon;
  final int total;
  final int delivered;
  final int notDelivered;

  factory Destination.fromJson(Map<String, dynamic> json) => _$DestinationFromJson(json);

  Map<String, dynamic> toJson() => _$DestinationToJson(this);

  @override
  List<Object?> get props => [id, country, city, icon, total, delivered, notDelivered];
}
