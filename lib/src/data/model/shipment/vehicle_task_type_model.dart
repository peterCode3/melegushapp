import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:melegush/src/data/data.dart';

part 'vehicle_task_type_model.g.dart';

@JsonSerializable()
class VehicleTaskTypeDataList extends Equatable {
  const VehicleTaskTypeDataList({required this.page, required this.results});

  final PageMetadata? page;
  final List<VehicleTaskTypeData>? results;

  factory VehicleTaskTypeDataList.fromJson(Map<String, dynamic> json) => _$VehicleTaskTypeDataListFromJson(json);

  Map<String, dynamic> toJson() => _$VehicleTaskTypeDataListToJson(this);

  @override
  List<Object?> get props => [page, results];
}

@JsonSerializable()
class VehicleTaskTypeData extends Equatable {
  const VehicleTaskTypeData({required this.id, required this.name, required this.assignedTo, required this.icon});

  final int id;
  final LocalizedValue? name;

  @JsonKey(name: 'assigned_to')
  final List<AssignedTo>? assignedTo;
  final FileAttachment? icon;

  factory VehicleTaskTypeData.fromJson(Map<String, dynamic> json) => _$VehicleTaskTypeDataFromJson(json);

  Map<String, dynamic> toJson() => _$VehicleTaskTypeDataToJson(this);

  @override
  List<Object?> get props => [id, name, assignedTo, icon];
}

@JsonSerializable()
class AssignedTo extends Equatable {
  const AssignedTo({required this.id, required this.firstName, required this.lastName, required this.fullName});

  final int id;

  @JsonKey(name: 'first_name')
  final String firstName;

  @JsonKey(name: 'last_name')
  final String lastName;

  @JsonKey(name: 'full_name')
  final String fullName;

  factory AssignedTo.fromJson(Map<String, dynamic> json) => _$AssignedToFromJson(json);

  Map<String, dynamic> toJson() => _$AssignedToToJson(this);

  @override
  List<Object?> get props => [id, firstName, lastName, fullName];
}
