import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/presentation/presentation.dart';
import 'package:melegush/src/utils/utils.dart';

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
              ShellRoute(
                routes: [
                  GoRoute(
                    path: 'logistic/vehicle',
                    builder: (context, state) {
                      return const LogisticVehiclesScreen();
                    },
                    routes: [
                      GoRoute(
                        path: 'view/:id',
                        builder: (context, state) {
                          final id = state.pathParameters['id'].toInt();
                          LogisticVehicleData? vehicleData;
                          if (state.extra case {'vehicle': LogisticVehicleData data}) {
                            vehicleData = data;
                          }
                          return ViewVehicleScreen(id: id, vehicleData: vehicleData);
                        },
                      ),

                      GoRoute(
                        path: 'create',
                        builder: (context, state) {
                          return const ManageLogisticVehicleScreen();
                        },
                      ),
                      GoRoute(
                        path: 'edit/:id',
                        builder: (context, state) {
                          final id = state.pathParameters['id'].toInt();
                          LogisticVehicleData? vehicleData;
                          if (state.extra case {'vehicle': LogisticVehicleData data}) {
                            vehicleData = data;
                          }
                          return ManageLogisticVehicleScreen(id: id, data: vehicleData);
                        },
                      ),
                    ],
                  ),
                ],
                builder: (context, state, child) {
                  return LogisticVehiclesShellBuilder(child: child);
                },
              ),

              ShellRoute(
                routes: [
                  GoRoute(
                    path: 'logistic/destination',
                    builder: (context, state) {
                      return const LogisticDestinationsScreen();
                    },
                    routes: [
                      GoRoute(
                        path: 'view/:id',
                        builder: (context, state) {
                          final id = state.pathParameters['id'].toInt();
                          LogisticDestinationData? destinationData;
                          if (state.extra case {'destination': LogisticDestinationData data}) {
                            destinationData = data;
                          }
                          return ViewDestinationScreen(id: id, destinationData: destinationData);
                        },
                      ),
                      GoRoute(
                        path: 'create',
                        builder: (context, state) {
                          return const ManageLogisticDestinationScreen();
                        },
                      ),
                      GoRoute(
                        path: 'edit/:id',
                        builder: (context, state) {
                          final id = state.pathParameters['id'].toInt();
                          LogisticDestinationData? destinationData;
                          if (state.extra case {'destination': LogisticDestinationData data}) {
                            destinationData = data;
                          }
                          return ManageLogisticDestinationScreen(id: id, data: destinationData);
                        },
                      ),
                    ],
                  ),
                ],
                builder: (context, state, child) {
                  return LogisticDestinationsShellBuilder(child: child);
                },
              ),

              ShellRoute(
                routes: [
                  GoRoute(
                    path: 'logistic/delivery-status',
                    builder: (context, state) {
                      return const LogisticDeliveryStatusesScreen();
                    },
                    routes: [
                      GoRoute(
                        path: 'view/:id',
                        builder: (context, state) {
                          final id = state.pathParameters['id'].toInt();
                          LogisticDeliveryStatusData? deliveryStatusData;
                          if (state.extra case {'deliveryStatus': LogisticDeliveryStatusData data}) {
                            deliveryStatusData = data;
                          }
                          return ViewDeliveryStatusScreen(id: id, deliveryStatusData: deliveryStatusData);
                        },
                      ),
                      GoRoute(
                        path: 'create',
                        builder: (context, state) {
                          return const ManageLogisticDeliveryStatusScreen();
                        },
                      ),
                      GoRoute(
                        path: 'edit/:id',
                        builder: (context, state) {
                          final id = state.pathParameters['id'].toInt();
                          LogisticDeliveryStatusData? deliveryStatusData;
                          if (state.extra case {'deliveryStatus': LogisticDeliveryStatusData data}) {
                            deliveryStatusData = data;
                          }
                          return ManageLogisticDeliveryStatusScreen(id: id, data: deliveryStatusData);
                        },
                      ),
                    ],
                  ),
                ],
                builder: (context, state, child) {
                  return LogisticDeliveryStatusShellBuilder(child: child);
                },
              ),

              ShellRoute(
                routes: [
                  GoRoute(
                    path: 'logistic/vehicle-photo-category',
                    builder: (context, state) {
                      return const LogisticPhotoCategoriesScreen();
                    },
                    routes: [
                      GoRoute(
                        path: 'view/:id',
                        builder: (context, state) {
                          final id = state.pathParameters['id'].toInt();
                          LogisticPhotoCategoryData? taskData;
                          if (state.extra case {'photoCategory': LogisticPhotoCategoryData data}) {
                            taskData = data;
                          }
                          return ViewPhotoCategoryScreen(id: id, photoCategoryData: taskData);
                        },
                      ),
                      GoRoute(
                        path: 'create',
                        builder: (context, state) {
                          return const ManageLogisticPhotoCategoryScreen();
                        },
                      ),
                      GoRoute(
                        path: 'edit/:id',
                        builder: (context, state) {
                          final id = state.pathParameters['id'].toInt();
                          LogisticPhotoCategoryData? categoryData;
                          if (state.extra case {'photoCategory': LogisticPhotoCategoryData data}) {
                            categoryData = data;
                          }
                          return ManageLogisticPhotoCategoryScreen(id: id, data: categoryData);
                        },
                      ),
                    ],
                  ),
                ],
                builder: (context, state, child) {
                  return LogisticPhotoCategoryShellBuilder(child: child);
                },
              ),

              ShellRoute(
                routes: [
                  GoRoute(
                    path: 'logistic/invoice',
                    builder: (context, state) {
                      return const LogisticInvoicesScreen();
                    },
                    routes: [
                      GoRoute(
                        path: 'create',
                        builder: (context, state) {
                          return const CreateLogisticInvoiceScreen();
                        },
                      ),
                      GoRoute(
                        path: 'edit/:id',
                        builder: (context, state) {
                          final id = state.pathParameters['id'].toInt();
                          LogisticInvoiceData? invoiceData;
                          if (state.extra case {'invoice': LogisticInvoiceData data}) {
                            invoiceData = data;
                          }
                          return EditLogisticInvoiceScreen(id: id, data: invoiceData);
                        },
                      ),
                      GoRoute(
                        path: 'pdf/:id',
                        pageBuilder: (context, state) {
                          final id = state.pathParameters['id'].toInt();
                          return MaterialPage(
                            maintainState: true,
                            fullscreenDialog: true,
                            child: LogisticInvoicePdfScreen(id: id),
                          );
                        },
                      ),
                    ],
                  ),
                ],
                builder: (context, state, child) {
                  return LogisticInvoicesShellBuilder(child: child);
                },
              ),

              GoRoute(
                path: 'logistic/vehicle-task',
                builder: (context, state) {
                  return const LogisticVehicleTasksScreen();
                },
                routes: [
                  GoRoute(
                    path: 'view/:id',
                    builder: (context, state) {
                      final id = state.pathParameters['id'].toInt();
                      LogisticVehicleTaskData? taskData;
                      if (state.extra case {'taskData': LogisticVehicleTaskData data}) {
                        taskData = data;
                      }
                      return ViewTaskScreen(id: id, taskData: taskData);
                    },
                  ),
                ],
              ),

              GoRoute(
                path: 'logistic/my-vehicle-task',
                builder: (context, state) {
                  return const LogisticMyVehicleTasksScreen();
                },
                routes: [
                  GoRoute(
                    path: 'view/:id',
                    builder: (context, state) {
                      final id = state.pathParameters['id'].toInt();
                      LogisticMyVehicleTaskData? myTaskData;
                      if (state.extra case {'myTaskData': LogisticMyVehicleTaskData data}) {
                        myTaskData = data;
                      }
                      return ViewMyTaskScreen(id: id, myTaskData: myTaskData);
                    },
                  ),
                ],
              ),

              ShellRoute(
                routes: [
                  GoRoute(
                    path: 'logistic/pricing',
                    builder: (context, state) {
                      return const LogisticCustomerInvoiceScreen();
                    },
                    routes: [
                      GoRoute(
                        path: 'create',
                        builder: (context, state) {
                          return const ManageLogisticCustomerInvoiceScreen();
                        },
                      ),
                      GoRoute(
                        path: 'edit/:id',
                        builder: (context, state) {
                          final id = state.pathParameters['id'].toInt();
                          LogisticCustomerInvoiceData? invoiceData;
                          if (state.extra case {'invoice': LogisticCustomerInvoiceData data}) {
                            invoiceData = data;
                          }
                          return ManageLogisticCustomerInvoiceScreen(id: id, invoiceData: invoiceData);
                        },
                      ),
                    ],
                  ),
                ],
                builder: (context, state, child) {
                  return LogisticCustomerInvoiceShellBuilder(child: child);
                },
              ),

              // shipment routes
              ShellRoute(
                routes: [
                  GoRoute(
                    path: 'shipment/shipment',
                    builder: (context, state) {
                      return const ShipmentsScreen();
                    },
                    routes: [
                      GoRoute(
                        path: 'view/:id',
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
                        path: 'create',
                        builder: (context, state) {
                          return const CreateShipmentScreen();
                        },
                      ),
                      GoRoute(
                        path: 'edit/:id',
                        builder: (context, state) {
                          final id = state.pathParameters['id'].toInt();
                          ShipmentData? shipmentData;
                          if (state.extra case {'shipmentData': ShipmentData data}) {
                            shipmentData = data;
                          }
                          return EditShipmentScreen(id: id, data: shipmentData);
                        },
                      ),
                    ],
                  ),
                ],
                builder: (context, state, child) {
                  return ShipmentsShellBuilder(child: child);
                },
              ),

              ShellRoute(
                routes: [
                  GoRoute(
                    path: 'shipment/shipment-type',
                    builder: (context, state) {
                      return const ShipmentTypesScreen();
                    },
                    routes: [
                      GoRoute(
                        path: 'view/:id',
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
                        path: 'create',
                        builder: (context, state) {
                          return const ManageShipmentTypeScreen();
                        },
                      ),
                      GoRoute(
                        path: 'edit/:id',
                        builder: (context, state) {
                          final id = state.pathParameters['id'].toInt();
                          ShipmentTypeData? shipmentTypeData;
                          if (state.extra case {'shipmentTypeData': ShipmentTypeData data}) {
                            shipmentTypeData = data;
                          }
                          return ManageShipmentTypeScreen(id: id, data: shipmentTypeData);
                        },
                      ),
                    ],
                  ),
                ],
                builder: (context, state, child) {
                  return ShipmentTypesShellBuilder(child: child);
                },
              ),

              ShellRoute(
                routes: [
                  GoRoute(
                    path: 'shipment/shipment-company',
                    builder: (context, state) {
                      return const ShipmentCompanyScreen();
                    },
                    routes: [
                      GoRoute(
                        path: 'view/:id',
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
                        path: 'create',
                        builder: (context, state) {
                          return const ManageShipmentCompanyScreen();
                        },
                      ),
                      GoRoute(
                        path: 'edit/:id',
                        builder: (context, state) {
                          final id = state.pathParameters['id'].toInt();
                          ShipmentCompanyData? shipmentCompanyData;
                          if (state.extra case {'shipmentCompanyData': ShipmentCompanyData data}) {
                            shipmentCompanyData = data;
                          }
                          return ManageShipmentCompanyScreen(id: id, data: shipmentCompanyData);
                        },
                      ),
                    ],
                  ),
                ],
                builder: (context, state, child) {
                  return ShipmentCompaniesShellBuilder(child: child);
                },
              ),

              ShellRoute(
                routes: [
                  GoRoute(
                    path: 'shipment/vehicle-task-type',
                    builder: (context, state) {
                      return const ShipmentVehicleTaskTypesScreen();
                    },
                    routes: [
                      GoRoute(
                        path: 'view/:id',
                        builder: (context, state) {
                          final id = state.pathParameters['id'].toInt();
                          VehicleTaskTypeData? vehicleTaskTypeData;
                          if (state.extra case {'vehicleTaskTypeData': VehicleTaskTypeData data}) {
                            vehicleTaskTypeData = data;
                          }
                          return ViewVehicleTaskTypeScreen(id: id, vehicleTaskTypeData: vehicleTaskTypeData);
                        },
                      ),
                      GoRoute(
                        path: 'create',
                        builder: (context, state) {
                          return const ManageShipmentVehicleTaskTypeScreen();
                        },
                      ),
                      GoRoute(
                        path: 'edit/:id',
                        builder: (context, state) {
                          final id = state.pathParameters['id'].toInt();
                          VehicleTaskTypeData? vehicleTaskTypeData;
                          if (state.extra case {'vehicleTaskTypeData': VehicleTaskTypeData data}) {
                            vehicleTaskTypeData = data;
                          }
                          return ManageShipmentVehicleTaskTypeScreen(id: id, data: vehicleTaskTypeData);
                        },
                      ),
                    ],
                  ),
                ],
                builder: (context, state, child) {
                  return ShipmentVehicleTaskTypesShellBuilder(child: child);
                },
              ),

              // finance routes
              ShellRoute(
                routes: [
                  GoRoute(
                    path: 'finance/customer-invoice',
                    builder: (context, state) {
                      return const FinanceCustomerInvoiceScreen();
                    },
                    routes: [
                      GoRoute(
                        path: 'create',
                        builder: (context, state) {
                          return const ManageFinanceCustomerInvoiceScreen();
                        },
                      ),
                      GoRoute(
                        path: 'pdf/:id',
                        pageBuilder: (context, state) {
                          final id = state.pathParameters['id'].toInt();
                          return MaterialPage(
                            maintainState: true,
                            fullscreenDialog: true,
                            child: FinanceCustomerInvoicePdfScreen(id: id),
                          );
                        },
                      ),
                      GoRoute(
                        path: 'edit/:id',
                        builder: (context, state) {
                          final id = state.pathParameters['id'].toInt();
                          FinanceInvoiceData? invoiceData;
                          if (state.extra case {'invoice': FinanceInvoiceData data}) {
                            invoiceData = data;
                          }
                          return ManageFinanceCustomerInvoiceScreen(id: id, data: invoiceData);
                        },
                      ),
                      GoRoute(
                        path: 'detail-template',
                        builder: (context, state) {
                          return const FinanceInvoiceTemplateScreen();
                        },
                        routes: [
                          GoRoute(
                            path: 'create',
                            builder: (context, state) {
                              return const ManageFinanceInvoiceTemplateScreen();
                            },
                          ),
                          GoRoute(
                            path: 'edit/:id',
                            builder: (context, state) {
                              final id = state.pathParameters['id'].toInt();
                              FinanceInvoiceTemplateData? templateData;
                              if (state.extra case {'template': FinanceInvoiceTemplateData data}) {
                                templateData = data;
                              }
                              return ManageFinanceInvoiceTemplateScreen(id: id, data: templateData);
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
                builder: (context, state, child) {
                  return FinanceCustomerInvoiceShellBuilder(child: child);
                },
              ),
              ShellRoute(
                routes: [
                  GoRoute(
                    path: 'finance/my-invoice',
                    builder: (context, state) {
                      return const FinanceMyInvoiceScreen();
                    },
                  ),
                ],
                builder: (context, state, child) {
                  return FinanceMyInvoiceShellBuilder(child: child);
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
