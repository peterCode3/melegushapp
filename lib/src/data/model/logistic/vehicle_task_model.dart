import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:melegush/src/core/base/base_entity.dart';
import 'package:melegush/src/data/data.dart';

part 'vehicle_task_model.g.dart';

@JsonSerializable()
class LogisticVehicleTaskList extends Equatable {
  const LogisticVehicleTaskList({required this.page, this.results = const []});

  final PageMetadata page;
  final List<LogisticVehicleTaskData> results;

  factory LogisticVehicleTaskList.fromJson(Map<String, dynamic> json) => _$LogisticVehicleTaskListFromJson(json);

  Map<String, dynamic> toJson() => _$LogisticVehicleTaskListToJson(this);

  @override
  List<Object?> get props => [page, results];
}

@JsonEnum(valueField: 'value')
enum LogisticTaskStatus {
  pending('pending'),
  inProcess('in_process'),
  cancelled('cancelled'),
  completed('completed');

  final String value;

  const LogisticTaskStatus(this.value);
}

abstract base class BaseLogisticVehicleTaskData extends BaseEntity {
  const BaseLogisticVehicleTaskData({
    required super.id,
    required this.taskType,
    this.note = '',
    this.status = LogisticTaskStatus.pending,
    this.createdAt,
  });

  final VehicleTaskType taskType;
  final String note;
  final LogisticTaskStatus status;
  @dateTimeFieldNullable
  final DateTime? createdAt;

  @override
  List<Object?> get props => [id, taskType, note, status];
}

@JsonSerializable()
final class LogisticVehicleTaskData extends BaseLogisticVehicleTaskData {
  const LogisticVehicleTaskData({
    required super.id,
    required super.taskType,
    required this.vehicle,
    super.note = '',
    super.status = LogisticTaskStatus.pending,
    super.createdAt,
  });

  factory LogisticVehicleTaskData.fromJson(Map<String, dynamic> json) => _$LogisticVehicleTaskDataFromJson(json);

  final PartialLogisticVehicleData vehicle;

  @override
  List<Object?> get props => [id, taskType, vehicle, note, status];

  Map<String, dynamic> toJson() => _$LogisticVehicleTaskDataToJson(this);
}

@JsonSerializable()
final class LogisticVehicleTaskDetail extends BaseLogisticVehicleTaskData {
  const LogisticVehicleTaskDetail({
    required super.id,
    required super.taskType,
    required this.vehicle,
    super.note = '',
    super.status = LogisticTaskStatus.pending,
    super.createdAt,
  });

  factory LogisticVehicleTaskDetail.fromJson(Map<String, dynamic> json) => _$LogisticVehicleTaskDetailFromJson(json);

  final LogisticVehicleData vehicle;

  @override
  List<Object?> get props => [id, taskType, vehicle, note, status];

  Map<String, dynamic> toJson() => _$LogisticVehicleTaskDetailToJson(this);
}

@JsonSerializable()
final class VehicleTaskType extends BaseEntity {
  const VehicleTaskType({required super.id, required this.name, this.assignedTo = const [], required this.icon});

  final String name;
  final List<CustomerData> assignedTo;
  final FileAttachment? icon;

  factory VehicleTaskType.fromJson(Map<String, dynamic> json) => _$VehicleTaskTypeFromJson(json);

  Map<String, dynamic> toJson() => _$VehicleTaskTypeToJson(this);

  @override
  List<Object?> get props => [id, name, assignedTo, icon];
}
