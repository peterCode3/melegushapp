import 'package:equatable/equatable.dart';
import 'package:melegush/src/data/data.dart';

class CustomerDashboardState extends Equatable {
  const CustomerDashboardState({
    this.vehicles = 0,
    this.tasks = 0,
    this.vehicleStatusCount = const LogisticVehicleStatusCount(),
  });

  final int vehicles;
  final LogisticVehicleStatusCount vehicleStatusCount;
  final int tasks;

  @override
  List<Object?> get props => [vehicles, vehicleStatusCount, tasks];

  CustomerDashboardState copyWith({int? vehicles, LogisticVehicleStatusCount? vehicleStatusCount, int? tasks}) {
    return CustomerDashboardState(
      vehicles: vehicles ?? this.vehicles,
      vehicleStatusCount: vehicleStatusCount ?? this.vehicleStatusCount,
      tasks: tasks ?? this.tasks,
    );
  }
}
