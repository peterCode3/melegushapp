import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:melegush/src/data/data.dart';

part 'shipment.g.dart';

@JsonSerializable()
final class ShipmentListRequest extends Equatable {
  const ShipmentListRequest({required this.page, required this.pageSize, this.search});

  factory ShipmentListRequest.fromJson(Map<String, dynamic> json) => _$ShipmentListRequestFromJson(json);

  final int page;
  final int pageSize;
  final String? search;

  @override
  List<Object?> get props => [page, pageSize, search];

  Map<String, dynamic> toJson() => _$ShipmentListRequestToJson(this);
}

@JsonSerializable(includeIfNull: true)
class CreateUpdateShipmentCompanyRequestData extends Equatable {
  const CreateUpdateShipmentCompanyRequestData({
    required this.id,
    required this.name,
    required this.shipmentType,
    required this.icon,
  });

  final int? id;
  final String name;
  final List<int> shipmentType;
  final int? icon;

  factory CreateUpdateShipmentCompanyRequestData.fromJson(Map<String, dynamic> json) =>
      _$CreateUpdateShipmentCompanyRequestDataFromJson(json);

  Map<String, dynamic> toJson() => _$CreateUpdateShipmentCompanyRequestDataToJson(this);

  @override
  List<Object?> get props => [id, name, shipmentType, icon];
}

@JsonSerializable(includeIfNull: true)
class CreateUpdateShipmentTypeRequestData extends Equatable {
  const CreateUpdateShipmentTypeRequestData({
    required this.initialStatus,
    required this.name,
    required this.id,
    required this.completeStatus,
    required this.icon,
  });

  final int? id;
  final LocalizedValue? name;
  final int? initialStatus;
  final int? completeStatus;
  final int? icon;

  factory CreateUpdateShipmentTypeRequestData.fromJson(Map<String, dynamic> json) =>
      _$CreateUpdateShipmentTypeRequestDataFromJson(json);

  Map<String, dynamic> toJson() => _$CreateUpdateShipmentTypeRequestDataToJson(this);

  @override
  List<Object?> get props => [id, name, initialStatus, completeStatus, icon];
}

@JsonSerializable(includeIfNull: true)
class CreateUpdateVehicleTaskTypeRequestData extends Equatable {
  const CreateUpdateVehicleTaskTypeRequestData({
    required this.id,
    required this.name,
    required this.assignedTo,
    required this.icon,
  });

  final int? id;
  final LocalizedValue name;
  final List<int> assignedTo;
  final int? icon;

  factory CreateUpdateVehicleTaskTypeRequestData.fromJson(Map<String, dynamic> json) =>
      _$CreateUpdateVehicleTaskTypeRequestDataFromJson(json);

  Map<String, dynamic> toJson() => _$CreateUpdateVehicleTaskTypeRequestDataToJson(this);

  @override
  List<Object?> get props => [id, name, assignedTo, icon];
}

@JsonSerializable(includeIfNull: true)
class CreateShipmentRequestData extends Equatable {
  const CreateShipmentRequestData({required this.shipmentType, required this.datetime});

  final int shipmentType;
  final String datetime;

  factory CreateShipmentRequestData.fromJson(Map<String, dynamic> json) => _$CreateShipmentRequestDataFromJson(json);

  Map<String, dynamic> toJson() => _$CreateShipmentRequestDataToJson(this);

  @override
  List<Object?> get props => [shipmentType, datetime];
}

@JsonSerializable(includeIfNull: true)
class UpdateShipmentRequestData extends Equatable {
  const UpdateShipmentRequestData({
    required this.id,
    required this.shipmentType,
    required this.company,
    required this.datetime,
    required this.completeDatetime,
    required this.completed,
    required this.vehicles,
    required this.documents,
  });

  final int id;
  final int shipmentType;
  final int company;
  final String datetime;
  final String? completeDatetime;
  final bool completed;
  final List<Map<String, dynamic>> vehicles;
  final List<Map<String, dynamic>> documents;

  factory UpdateShipmentRequestData.fromJson(Map<String, dynamic> json) => _$UpdateShipmentRequestDataFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateShipmentRequestDataToJson(this);

  @override
  List<Object?> get props => [shipmentType, datetime];
}

