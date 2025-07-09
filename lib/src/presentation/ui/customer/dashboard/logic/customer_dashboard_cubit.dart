import 'package:flutter/material.dart';
import 'package:melegush/src/core/base/base_cubit.dart';
import 'package:melegush/src/data/data.dart';

import 'customer_dashboard_state.dart';

final class CustomerDashboardCubit extends BaseCubit<CustomerDashboardState> {
  CustomerDashboardCubit({
    required this.logisticRepository,
  }) : super(const CustomerDashboardState());

  @protected
  final LogisticRepository logisticRepository;

  Future<void> fetchData() async {
    await Future.wait([
      _fetchVehiclesCount(),
      // _fetchVehicleTasks(),
      _fetchVehicleStatusCount(),
      _fetchInvoicesCount(),
    ]);
  }

  Future<void> _fetchVehiclesCount() async {
    final result = await processRequest(logisticRepository.getVehiclesCount);
    if (result != null) {
      emit(state.copyWith(vehicles: result));
    }
  }

  /*
  Future<void> _fetchVehicleTasks() async {
    final result = await processRequest(logisticRepository.getMyVehicleTasksCount);
    if (result != null) {
      emit(state.copyWith(tasks: result));
    }
  }
  */

  Future<void> _fetchVehicleStatusCount() async {
    final result = await processRequest(logisticRepository.getVehicleStatusCount);
    if (result != null) {
      emit(state.copyWith(vehicleStatusCount: result));
    }
  }

  Future<void> _fetchInvoicesCount() async {
    final result = await processRequest(logisticRepository.getInvoicesCount);
    if (result != null) {
      emit(state.copyWith(invoices: result));
    }
  }
}
