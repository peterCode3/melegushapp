import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';

part 'vehicle_task_type_model.g.dart';

@JsonSerializable()
class VehicleTaskTypeDataList extends Equatable {
  const VehicleTaskTypeDataList({required this.page, this.results = const []});

  final PageMetadata page;
  final List<VehicleTaskTypeData> results;

  factory VehicleTaskTypeDataList.fromJson(Map<String, dynamic> json) => _$VehicleTaskTypeDataListFromJson(json);

  Map<String, dynamic> toJson() => _$VehicleTaskTypeDataListToJson(this);

  @override
  List<Object?> get props => [page, results];
}

@JsonSerializable()
final class VehicleTaskTypeData extends BaseEntity {
  const VehicleTaskTypeData({required super.id, required this.name, this.assignedTo = const [], required this.icon});

  final LocalizedValue name;
  final List<CustomerData> assignedTo;
  final FileAttachment? icon;

  factory VehicleTaskTypeData.fromJson(Map<String, dynamic> json) => _$VehicleTaskTypeDataFromJson(json);

  Map<String, dynamic> toJson() => _$VehicleTaskTypeDataToJson(this);

  @override
  List<Object?> get props => [id, name, assignedTo, icon];
}

@JsonSerializable()
class VehicleTaskTypeFormData extends Equatable {
  const VehicleTaskTypeFormData({this.data, this.employees = const []});

  final VehicleTaskTypeData? data;
  final List<CustomerData> employees;

  factory VehicleTaskTypeFormData.fromJson(Map<String, dynamic> json) =>
      _$VehicleTaskTypeFormDataFromJson(json);

  Map<String, dynamic> toJson() => _$VehicleTaskTypeFormDataToJson(this);

  @override
  List<Object?> get props => [data, employees];
}
