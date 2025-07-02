import 'package:equatable/equatable.dart';
import 'package:melegush/src/data/data.dart';

class CustomerDashboardState extends Equatable {
  const CustomerDashboardState({
    this.vehicles = 0,
    this.tasks = 0,
    this.invoices = 0,
    this.vehicleStatusCount = const LogisticVehicleStatusCount(),
    this.invoicesStatusCounts = const InvoicesStatusCounts(),
  });

  final int vehicles;
  final LogisticVehicleStatusCount vehicleStatusCount;
  final InvoicesStatusCounts invoicesStatusCounts;
  final int tasks;
  final int invoices;

  @override
  List<Object?> get props => [vehicles, vehicleStatusCount, invoicesStatusCounts, tasks, invoices];

  CustomerDashboardState copyWith({
    int? vehicles,
    LogisticVehicleStatusCount? vehicleStatusCount,
    InvoicesStatusCounts? invoicesStatusCounts,
    int? tasks,
    int? invoices,
  }) {
    return CustomerDashboardState(
      vehicles: vehicles ?? this.vehicles,
      vehicleStatusCount: vehicleStatusCount ?? this.vehicleStatusCount,
      invoicesStatusCounts: invoicesStatusCounts ?? this.invoicesStatusCounts,
      tasks: tasks ?? this.tasks,
      invoices: invoices ?? this.invoices,
    );
  }
}
