import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:melegush/src/core/base/base_entity.dart';
import 'package:melegush/src/data/data.dart';

part 'my_task_model.g.dart';

@JsonSerializable()
class LogisticMyVehicleTaskList extends Equatable {
  const LogisticMyVehicleTaskList({required this.page, required this.results});

  final PageMetadata? page;
  final List<LogisticMyVehicleTaskData>? results;

  factory LogisticMyVehicleTaskList.fromJson(Map<String, dynamic> json) => _$LogisticMyVehicleTaskListFromJson(json);

  Map<String, dynamic> toJson() => _$LogisticMyVehicleTaskListToJson(this);

  @override
  List<Object?> get props => [page, results];
}

@JsonSerializable()
final class LogisticMyVehicleTaskData extends BaseEntity {
  const LogisticMyVehicleTaskData({
    required super.id,
    required this.taskType,
    required this.vehicle,
    required this.note,
    required this.status,
  });

  factory LogisticMyVehicleTaskData.fromJson(Map<String, dynamic> json) => _$LogisticMyVehicleTaskDataFromJson(json);

  final String taskType;
  final String vehicle;
  final String note;
  final String status;

  @override
  List<Object?> get props => [id, taskType, vehicle, note, status];

  Map<String, dynamic> toJson() => _$LogisticMyVehicleTaskDataToJson(this);
}