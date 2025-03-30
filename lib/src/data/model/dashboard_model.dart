import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'dashboard_model.g.dart';

@JsonSerializable()
class DashboardData extends Equatable {
  const DashboardData({
    required this.primaryCurrency,
    required this.totalVehicles,
    required this.totalShipments,
    required this.totalCustomers,
    required this.statusesWithVehicleCount,
    required this.usersByVehiclesCount,
    required this.userFinances,
    required this.vehiclesByDestination,
  });

  final PrimaryCurrency? primaryCurrency;
  final int? totalVehicles;
  final int? totalShipments;
  final int? totalCustomers;
  final StatusesWithVehicleCount? statusesWithVehicleCount;
  final UsersByVehiclesCount? usersByVehiclesCount;
  final List<UserFinance>? userFinances;
  final VehiclesByDestination? vehiclesByDestination;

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
class PrimaryCurrency extends Equatable {
  const PrimaryCurrency({required this.id, required this.name, required this.code, required this.icon});

  final int? id;
  final String? name;
  final String? code;
  final dynamic icon;

  factory PrimaryCurrency.fromJson(Map<String, dynamic> json) => _$PrimaryCurrencyFromJson(json);

  Map<String, dynamic> toJson() => _$PrimaryCurrencyToJson(this);

  @override
  List<Object?> get props => [id, name, code, icon];
}

@JsonSerializable()
class StatusesWithVehicleCount extends Equatable {
  const StatusesWithVehicleCount({required this.statuses, required this.emptyStatus});

  final List<Status>? statuses;

  final int? emptyStatus;

  factory StatusesWithVehicleCount.fromJson(Map<String, dynamic> json) => _$StatusesWithVehicleCountFromJson(json);

  Map<String, dynamic> toJson() => _$StatusesWithVehicleCountToJson(this);

  @override
  List<Object?> get props => [statuses, emptyStatus];
}

@JsonSerializable()
class Status extends Equatable {
  const Status({required this.id, required this.name, required this.icon, required this.vehicleCount});

  final int? id;
  final Name? name;
  final dynamic icon;

  final int? vehicleCount;

  factory Status.fromJson(Map<String, dynamic> json) => _$StatusFromJson(json);

  Map<String, dynamic> toJson() => _$StatusToJson(this);

  @override
  List<Object?> get props => [id, name, icon, vehicleCount];
}

@JsonSerializable()
class Name extends Equatable {
  const Name({required this.en, required this.ru});

  final String? en;
  final String? ru;

  factory Name.fromJson(Map<String, dynamic> json) => _$NameFromJson(json);

  Map<String, dynamic> toJson() => _$NameToJson(this);

  @override
  List<Object?> get props => [en, ru];
}

@JsonSerializable()
class UserFinance extends Equatable {
  const UserFinance({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.fullName,
    required this.totalUnpaidInvoiceAmount,
    required this.totalPaidInvoiceAmount,
    required this.balance,
  });

  final int? id;

  final String? firstName;

  final String? lastName;

  final String? fullName;

  final String? totalUnpaidInvoiceAmount;

  final String? totalPaidInvoiceAmount;
  final String? balance;

  factory UserFinance.fromJson(Map<String, dynamic> json) => _$UserFinanceFromJson(json);

  Map<String, dynamic> toJson() => _$UserFinanceToJson(this);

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
  const UsersByVehiclesCount({required this.customers, required this.unassociatedVehicles});

  final List<Customer>? customers;

  final UnassociatedVehicles? unassociatedVehicles;

  factory UsersByVehiclesCount.fromJson(Map<String, dynamic> json) => _$UsersByVehiclesCountFromJson(json);

  Map<String, dynamic> toJson() => _$UsersByVehiclesCountToJson(this);

  @override
  List<Object?> get props => [customers, unassociatedVehicles];
}

@JsonSerializable()
class Customer extends Equatable {
  const Customer({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.fullName,
    required this.total,
    required this.delivered,
    required this.notDelivered,
  });

  final int? id;

  final String? firstName;

  final String? lastName;

  final String? fullName;
  final int? total;
  final int? delivered;

  final int? notDelivered;

  factory Customer.fromJson(Map<String, dynamic> json) => _$CustomerFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerToJson(this);

  @override
  List<Object?> get props => [id, firstName, lastName, fullName, total, delivered, notDelivered];
}

@JsonSerializable()
class UnassociatedVehicles extends Equatable {
  const UnassociatedVehicles({required this.total, required this.delivered, required this.notDelivered});

  final int? total;
  final int? delivered;

  final int? notDelivered;

  factory UnassociatedVehicles.fromJson(Map<String, dynamic> json) => _$UnassociatedVehiclesFromJson(json);

  Map<String, dynamic> toJson() => _$UnassociatedVehiclesToJson(this);

  @override
  List<Object?> get props => [total, delivered, notDelivered];
}

@JsonSerializable()
class VehiclesByDestination extends Equatable {
  const VehiclesByDestination({required this.destinations, required this.unassociatedVehicles});

  final List<Destination>? destinations;

  final UnassociatedVehicles? unassociatedVehicles;

  factory VehiclesByDestination.fromJson(Map<String, dynamic> json) => _$VehiclesByDestinationFromJson(json);

  Map<String, dynamic> toJson() => _$VehiclesByDestinationToJson(this);

  @override
  List<Object?> get props => [destinations, unassociatedVehicles];
}

@JsonSerializable()
class Destination extends Equatable {
  const Destination({
    required this.id,
    required this.country,
    required this.city,
    required this.icon,
    required this.total,
    required this.delivered,
    required this.notDelivered,
  });

  final int? id;
  final Name? country;
  final Name? city;
  final DestinationIcon? icon;
  final int? total;
  final int? delivered;

  final int? notDelivered;

  factory Destination.fromJson(Map<String, dynamic> json) => _$DestinationFromJson(json);

  Map<String, dynamic> toJson() => _$DestinationToJson(this);

  @override
  List<Object?> get props => [id, country, city, icon, total, delivered, notDelivered];
}

@JsonSerializable()
class DestinationIcon extends Equatable {
  const DestinationIcon({
    required this.id,
    required this.file,
    required this.name,
    required this.type,
    required this.thumb,
    required this.fileSize,
  });

  final int? id;
  final String? file;
  final String? name;
  final String? type;
  final String? thumb;

  final int? fileSize;

  factory DestinationIcon.fromJson(Map<String, dynamic> json) => _$DestinationIconFromJson(json);

  Map<String, dynamic> toJson() => _$DestinationIconToJson(this);

  @override
  List<Object?> get props => [id, file, name, type, thumb, fileSize];
}
