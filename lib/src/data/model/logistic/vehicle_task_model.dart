import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:melegush/src/core/base/base_entity.dart';
import 'package:melegush/src/data/data.dart';

part 'vehicle_task_model.g.dart';

@JsonSerializable()
class LogisticVehicleTaskList extends Equatable {
  const LogisticVehicleTaskList({required this.page, required this.results});

  final PageMetadata? page;
  final List<LogisticVehicleTaskData>? results;

  factory LogisticVehicleTaskList.fromJson(Map<String, dynamic> json) => _$LogisticVehicleTaskListFromJson(json);

  Map<String, dynamic> toJson() => _$LogisticVehicleTaskListToJson(this);

  @override
  List<Object?> get props => [page, results];
}

@JsonSerializable()
final class LogisticVehicleTaskData extends BaseEntity {
  const LogisticVehicleTaskData({
    required super.id,
    required this.taskType,
    required this.vehicle,
    required this.note,
  });

  factory LogisticVehicleTaskData.fromJson(Map<String, dynamic> json) => _$LogisticVehicleTaskDataFromJson(json);

  final String taskType;
  final String vehicle;
  final String note;

  @override
  List<Object?> get props => [id, taskType, vehicle, note];

  Map<String, dynamic> toJson() => _$LogisticVehicleTaskDataToJson(this);
}
