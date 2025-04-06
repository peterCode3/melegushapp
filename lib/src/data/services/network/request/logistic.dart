import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'logistic.g.dart';

@JsonSerializable()
final class LogisticVehicleListRequest extends Equatable {
  const LogisticVehicleListRequest(
      {required this.page, required this.pageSize, this.search, this.type, this.status, this.groups});

  factory LogisticVehicleListRequest.fromJson(Map<String, dynamic> json) => _$LogisticVehicleListRequestFromJson(json);

  final int page;
  final int pageSize;
  final String? search;
  final String? status;
  final String? groups;
  final String? type;

  @override
  List<Object?> get props => [page, pageSize, search, status, groups, type];

  Map<String, dynamic> toJson() => _$LogisticVehicleListRequestToJson(this);
}
