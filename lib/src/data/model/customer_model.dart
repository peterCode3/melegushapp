import 'package:json_annotation/json_annotation.dart';
import 'package:melegush/src/core/base/base_entity.dart';

part 'customer_model.g.dart';

@JsonSerializable()
final class CustomerData extends BaseEntity {
  const CustomerData({
    required super.id,
    this.firstName = '',
    this.lastName = '',
    this.fullName = '',
    this.total = 0,
    this.delivered = 0,
    this.notDelivered = 0,
  });

  factory CustomerData.fromJson(Map<String, dynamic> json) => _$CustomerDataFromJson(json);

  final String firstName;
  final String lastName;
  final String fullName;
  final int total;
  final int delivered;
  final int notDelivered;

  @override
  List<Object?> get props => [id, firstName, lastName, fullName, total, delivered, notDelivered];

  Map<String, dynamic> toJson() => _$CustomerDataToJson(this);
}
