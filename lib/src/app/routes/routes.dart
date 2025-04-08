import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/data/model/logistic/delivery_status_model.dart';
import 'package:melegush/src/data/model/logistic/destination_model.dart';
import 'package:melegush/src/data/model/logistic/my_task_model.dart';
import 'package:melegush/src/data/model/logistic/photo_category_model.dart';
import 'package:melegush/src/data/model/logistic/vehicle_task_model.dart';
import 'package:melegush/src/data/model/shipment/shipment_company_model.dart';
import 'package:melegush/src/data/model/shipment/shipment_model.dart';
import 'package:melegush/src/data/model/shipment/shipment_type_model.dart';
import 'package:melegush/src/data/model/shipment/vehicle_task_type_model.dart';
import 'package:melegush/src/presentation/presentation.dart';
import 'package:melegush/src/presentation/ui/logistic/delivery_statuses/view/view_delivery_status_screen.dart';
import 'package:melegush/src/presentation/ui/logistic/destinations/view/view_destination_screen.dart';
import 'package:melegush/src/presentation/ui/logistic/my_tasks/view/view_my_task_screen.dart';
import 'package:melegush/src/presentation/ui/logistic/photo_categories/view/view_photo_category_screen.dart';
import 'package:melegush/src/presentation/ui/logistic/tasks/view/view_task_screen.dart';
import 'package:melegush/src/presentation/ui/logistic/vehicles/view/view_vehicle_screen.dart';
import 'package:melegush/src/presentation/ui/shipment/shipment_companies/view/view_shipment_company_screen.dart';
import 'package:melegush/src/presentation/ui/shipment/shipments/view/view_shipment_screen.dart';
import 'package:melegush/src/presentation/ui/shipment/vehicle_task_types/view/view_vehicle_task_type_screen.dart';
import 'package:melegush/src/utils/utils.dart';

import '../../presentation/ui/shipment/shipment_types/view/view_shipment_type_screen.dart';

class AppRoutes {
  AppRoutes({required this.navigatorKey, bool userAuthorized = false})
    : _userAuthorized = userAuthorized,
      _hasForceUpdate = false,
      _isUnderMaintenance = false;

  final GlobalKey<NavigatorState> navigatorKey;
  bool _userAuthorized;

  set userAuthorized(bool value) {
    if (value == _userAuthorized) return;
    _userAuthorized = value;
    if (value) {
      _goRouter.go('/');
    } else {
      _goRouter.go('/auth');
    }
  }

  bool _hasForceUpdate;

  set hasForceUpdate(bool value) {
    _hasForceUpdate = value;
  }

  bool _isUnderMaintenance;

  set isUnderMaintenance(bool value) {
    _isUnderMaintenance = value;
  }

  RouterConfig<Object> get routerConfig => _goRouter;

  FutureOr<String?> _checkAuthRedirect(BuildContext context, GoRouterState state) {
    if (_userAuthorized) return '/';
    return null;
  }

  String? _checkUserAuthorized(BuildContext context, GoRouterState state) {
    if (_userAuthorized) return null;
    return '/auth';
  }

  late final GoRouter _goRouter = GoRouter(
    navigatorKey: navigatorKey,
    debugLogDiagnostics: true,
    redirect: (context, state) {
      if (_hasForceUpdate) return '/force-update';
      if (_isUnderMaintenance) return '/maintenance';
      return null;
    },
    routes: [
      GoRoute(
        path: '/auth',
        redirect: _checkAuthRedirect,
        builder: (context, state) {
          return const AuthScreen();
        },
      ),
      ShellRoute(
        routes: [
          GoRoute(
            path: '/',
            redirect: _checkUserAuthorized,
            builder: (context, state) {
              return const DashboardScreen();
            },
            routes: [
              // logistic routes
              GoRoute(
                path: 'logistic/vehicle',
                builder: (context, state) {
                  return const LogisticVehiclesScreen();
                },
              ),
              GoRoute(
                path: 'logistic/vehicle/view/:id',
                builder: (context, state) {
                  final id = state.pathParameters['id'].toInt();
                  LogisticVehicleData? vehicleData;
                  if (state.extra case {'vehicleData': LogisticVehicleData data}) {
                    vehicleData = data;
                  }
                  return ViewVehicleScreen(id: id, vehicleData: vehicleData);
                },
              ),
              GoRoute(
                path: 'logistic/destination',
                builder: (context, state) {
                  return const LogisticDestinationsScreen();
                },
              ),
              GoRoute(
                path: 'logistic/destination/view/:id',
                builder: (context, state) {
                  final id = state.pathParameters['id'].toInt();
                  LogisticDestinationData? destinationData;
                  if (state.extra case {'destinationData': LogisticDestinationData data}) {
                    destinationData = data;
                  }
                  return ViewDestinationScreen(id: id, destinationData: destinationData);
                },
              ),
              GoRoute(
                path: 'logistic/delivery-status',
                builder: (context, state) {
                  return const LogisticDeliveryStatusesScreen();
                },
              ),
              GoRoute(
                path: 'logistic/delivery-status/view/:id',
                builder: (context, state) {
                  final id = state.pathParameters['id'].toInt();
                  LogisticDeliveryStatusData? deliveryStatusData;
                  if (state.extra case {'deliveryStatusData': LogisticDeliveryStatusData data}) {
                    deliveryStatusData = data;
                  }
                  return ViewDeliveryStatusScreen(id: id, deliveryStatusData: deliveryStatusData);
                },
              ),
              GoRoute(
                path: 'logistic/vehicle-photo-category',
                builder: (context, state) {
                  return const LogisticPhotoCategoriesScreen();
                },
              ),
              GoRoute(
                path: 'logistic/vehicle-photo-category/view/:id',
                builder: (context, state) {
                  final id = state.pathParameters['id'].toInt();
                  LogisticPhotoCategoryData? taskData;
                  if (state.extra case {'photoCategoryData': LogisticPhotoCategoryData data}) {
                    taskData = data;
                  }
                  return ViewPhotoCategoryScreen(id: id, photoCategoryData: taskData);
                },
              ),
              GoRoute(
                path: 'logistic/invoice',
                builder: (context, state) {
                  return const LogisticInvoicesScreen();
                },
              ),
              GoRoute(
                path: 'logistic/vehicle-task',
                builder: (context, state) {
                  return const LogisticVehicleTasksScreen();
                },
              ),
              GoRoute(
                path: 'logistic/vehicle-task/view/:id',
                builder: (context, state) {
                  final id = state.pathParameters['id'].toInt();
                  LogisticVehicleTaskData? taskData;
                  if (state.extra case {'taskData': LogisticVehicleTaskData data}) {
                    taskData = data;
                  }
                  return ViewTaskScreen(id: id, taskData: taskData);
                },
              ),
              GoRoute(
                path: 'logistic/my-vehicle-task',
                builder: (context, state) {
                  return const LogisticMyVehicleTasksScreen();
                },
              ),
              GoRoute(
                path: 'logistic/my-vehicle-task/view/:id',
                builder: (context, state) {
                  final id = state.pathParameters['id'].toInt();
                  LogisticMyVehicleTaskData? myTaskData;
                  if (state.extra case {'myTaskData': LogisticMyVehicleTaskData data}) {
                    myTaskData = data;
                  }
                  return ViewMyTaskScreen(id: id, myTaskData: myTaskData);
                },
              ),
              GoRoute(
                path: 'logistic/pricing',
                builder: (context, state) {
                  return const LogisticCustomerInvoiceScreen();
                },
              ),

              // shipment routes
              GoRoute(
                path: 'shipment/shipment',
                builder: (context, state) {
                  return const ShipmentsScreen();
                },
              ),
              GoRoute(
                path: 'shipment/shipment/view/:id',
                builder: (context, state) {
                  final id = state.pathParameters['id'].toInt();
                  ShipmentData? shipmentData;
                  if (state.extra case {'shipmentData': ShipmentData data}) {
                    shipmentData = data;
                  }
                  return ViewShipmentScreen(id: id, shipmentData: shipmentData);
                },
              ),
              GoRoute(
                path: 'shipment/shipment-type',
                builder: (context, state) {
                  return const ShipmentTypesScreen();
                },
              ),
              GoRoute(
                path: 'shipment/shipment-type/view/:id',
                builder: (context, state) {
                  final id = state.pathParameters['id'].toInt();
                  ShipmentTypeData? shipmentTypeData;
                  if (state.extra case {'shipmentTypeData': ShipmentTypeData data}) {
                    shipmentTypeData = data;
                  }
                  return ViewShipmentTypeScreen(id: id, shipmentTypeData: shipmentTypeData);
                },
              ),
              GoRoute(
                path: 'shipment/shipment-company',
                builder: (context, state) {
                  return const ShipmentCompanyScreen();
                },
              ),
              GoRoute(
                path: 'shipment/shipment-company/view/:id',
                builder: (context, state) {
                  final id = state.pathParameters['id'].toInt();
                  ShipmentCompanyData? shipmentCompanyData;
                  if (state.extra case {'shipmentCompanyData': ShipmentCompanyData data}) {
                    shipmentCompanyData = data;
                  }
                  return ViewShipmentCompanyScreen(id: id, shipmentCompanyData: shipmentCompanyData);
                },
              ),
              GoRoute(
                path: 'shipment/vehicle-task-type',
                builder: (context, state) {
                  return const ShipmentVehicleTaskTypesScreen();
                },
              ),
              GoRoute(
                path: 'shipment/vehicle-task-type/view/:id',
                builder: (context, state) {
                  final id = state.pathParameters['id'].toInt();
                  VehicleTaskTypeData? vehicleTaskTypeData;
                  if (state.extra case {'vehicleTaskTypeData': VehicleTaskTypeData data}) {
                    vehicleTaskTypeData = data;
                  }
                  return ViewVehicleTaskTypeScreen(id: id, vehicleTaskTypeData: vehicleTaskTypeData);
                },
              ),
              // finance routes
              GoRoute(
                path: 'finance/customer-invoice',
                builder: (context, state) {
                  return const FinanceCustomerInvoiceScreen();
                },
              ),
              GoRoute(
                path: 'finance/my-invoice',
                builder: (context, state) {
                  return const FinanceMyInvoiceScreen();
                },
              ),

              // user routes
              ShellRoute(
                routes: [
                  GoRoute(
                    path: 'user/user',
                    builder: (context, state) {
                      return const UsersScreen();
                    },
                    routes: [
                      GoRoute(
                        path: 'create',
                        builder: (context, state) {
                          return const ManageUserScreen();
                        },
                      ),
                      GoRoute(
                        path: 'view/:id',
                        builder: (context, state) {
                          final id = state.pathParameters['id'].toInt();
                          UserData? userData;
                          if (state.extra case {'user': UserData data}) {
                            userData = data;
                          }
                          return ViewUserScreen(id: id, userData: userData);
                        },
                      ),
                      GoRoute(
                        path: 'edit/:id',
                        builder: (context, state) {
                          final id = state.pathParameters['id'].toInt();
                          UserData? userData;
                          if (state.extra case {'user': UserData data}) {
                            userData = data;
                          }
                          return ManageUserScreen(id: id, userData: userData);
                        },
                      ),
                    ],
                  ),
                ],
                builder: (context, state, child) {
                  return UsersShellBuilder(child: child);
                },
              ),
              ShellRoute(
                routes: [
                  GoRoute(
                    path: 'user/group',
                    builder: (context, state) {
                      return const UserGroupsScreen();
                    },
                    routes: [
                      GoRoute(
                        path: 'create',
                        builder: (context, state) {
                          return const ManageGroupScreen();
                        },
                      ),
                      GoRoute(
                        path: 'view/:id',
                        builder: (context, state) {
                          final id = state.pathParameters['id'].toInt();
                          GroupData? groupData;
                          if (state.extra case {'group': GroupData data}) {
                            groupData = data;
                          }
                          return ViewGroupScreen(id: id, groupData: groupData);
                        },
                      ),
                      GoRoute(
                        path: 'edit/:id',
                        builder: (context, state) {
                          final id = state.pathParameters['id'].toInt();
                          GroupData? groupData;
                          if (state.extra case {'group': GroupData data}) {
                            groupData = data;
                          }
                          return ManageGroupScreen(id: id, groupData: groupData);
                        },
                      ),
                    ],
                  ),
                ],
                builder: (context, state, child) {
                  return GroupsShellBuilder(child: child);
                },
              ),

              // profile routes
              GoRoute(
                path: 'profile',
                builder: (context, state) {
                  return const ProfileScreen();
                },
              ),
              GoRoute(
                path: 'settings',
                builder: (context, state) {
                  return const SettingsScreen();
                },
              ),
            ],
          ),
        ],
        builder: (context, state, child) {
          return MainRouteShell(child: child);
        },
      ),
    ],
  );
}
