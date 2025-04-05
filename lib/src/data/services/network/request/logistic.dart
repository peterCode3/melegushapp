import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'logistic.g.dart';

@JsonSerializable()
final class LogisticVehicleListRequest extends Equatable {
  const LogisticVehicleListRequest({required this.page, required this.pageSize});

  factory LogisticVehicleListRequest.fromJson(Map<String, dynamic> json) => _$LogisticVehicleListRequestFromJson(json);

  final int page;
  final int pageSize;

  @override
  List<Object?> get props => [page, pageSize];

  Map<String, dynamic> toJson() => _$LogisticVehicleListRequestToJson(this);
}
