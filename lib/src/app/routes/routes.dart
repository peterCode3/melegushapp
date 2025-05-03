import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/presentation/helpers/user_permission_helper.dart';
import 'package:melegush/src/presentation/presentation.dart';
import 'package:melegush/src/utils/utils.dart';

class AppRoutes with ChangeNotifier {
  AppRoutes({required this.navigatorKey, bool userAuthorized = false}) : _userAuthorized = userAuthorized;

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
    notifyListeners();
  }

  RouterConfig<Object> get routerConfig => _goRouter;

  GoRouterRedirect _requirePermission(String permissionName, {String? redirectPath}) {
    return (context, state) {
      bool hasPermission = context.read<UserProfileBloc>().permissionChecker(permissionName);
      if (!hasPermission) return redirectPath ?? '/access-denied';
      return null;
    };
  }

  late final GoRouter _goRouter = GoRouter(
    navigatorKey: navigatorKey,
    debugLogDiagnostics: true,
    refreshListenable: this,
    routes: [
      GoRoute(
        path: '/auth',
        builder: (context, state) {
          return const AuthScreen();
        },
        redirect: (context, state) {
          if (_userAuthorized) return '/';
          return null;
        },
      ),
      GoRoute(
        path: '/access-denied',
        builder: (context, state) {
          return const AccessDeniedScreen();
        },
      ),
      ShellRoute(
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => const DashboardScreen(),
            redirect: (context, state) {
              if (!_userAuthorized) return '/auth';

              bool isCustomer = context.read<UserProfileBloc>().state.data?.isCustomer ?? true;
              if (isCustomer) return '/customer';

              return '/customer';
              // return null;
            },
            routes: [
              // logistic routes
              ShellRoute(
                routes: [
                  GoRoute(
                    path: 'logistic/vehicle',
                    builder: (context, state) => const LogisticVehiclesScreen(),
                    redirect: _requirePermission(UserPermissionConstants.viewLogisticVehicles),
                    routes: [
                      GoRoute(
                        path: 'view/:id',
                        builder: (context, state) {
                          final id = state.pathParameters['id'].toInt();
                          LogisticVehicleData? vehicleData;
                          if (state.extra case {'vehicle': LogisticVehicleData data}) {
                            vehicleData = data;
                          }
                          return VehicleInfoScreen(id: id, vehicleData: vehicleData);
                        },
                      ),
                      GoRoute(
                        path: 'create',
                        builder: (context, state) => const ManageLogisticVehicleScreen(),
                        redirect: _requirePermission(UserPermissionConstants.addLogisticVehicles),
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
                        redirect: _requirePermission(UserPermissionConstants.editLogisticVehicles),
                      ),
                    ],
                  ),
                ],
                builder: (context, state, child) => LogisticVehiclesShellBuilder(child: child),
              ),

              ShellRoute(
                routes: [
                  GoRoute(
                    path: 'logistic/destination',
                    builder: (context, state) => const LogisticDestinationsScreen(),
                    redirect: _requirePermission(UserPermissionConstants.viewLogisticDestinations),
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
                        builder: (context, state) => const ManageLogisticDestinationScreen(),
                        redirect: _requirePermission(UserPermissionConstants.addLogisticDestinations),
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
                        redirect: _requirePermission(UserPermissionConstants.editLogisticDestinations),
                      ),
                    ],
                  ),
                ],
                builder: (context, state, child) => LogisticDestinationsShellBuilder(child: child),
              ),

              ShellRoute(
                routes: [
                  GoRoute(
                    path: 'logistic/delivery-status',
                    builder: (context, state) => const LogisticDeliveryStatusesScreen(),
                    redirect: _requirePermission(UserPermissionConstants.viewLogisticDeliveryStatus),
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
                        builder: (context, state) => const ManageLogisticDeliveryStatusScreen(),
                        redirect: _requirePermission(UserPermissionConstants.addLogisticDeliveryStatus),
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
                        redirect: _requirePermission(UserPermissionConstants.editLogisticDeliveryStatus),
                      ),
                    ],
                  ),
                ],
                builder: (context, state, child) => LogisticDeliveryStatusShellBuilder(child: child),
              ),

              ShellRoute(
                routes: [
                  GoRoute(
                    path: 'logistic/vehicle-photo-category',
                    builder: (context, state) => const LogisticPhotoCategoriesScreen(),
                    redirect: _requirePermission(UserPermissionConstants.viewLogisticVehiclePhotoCategory),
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
                        builder: (context, state) => const ManageLogisticPhotoCategoryScreen(),
                        redirect: _requirePermission(UserPermissionConstants.addLogisticVehiclePhotoCategory),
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
                        redirect: _requirePermission(UserPermissionConstants.editLogisticVehiclePhotoCategory),
                      ),
                    ],
                  ),
                ],
                builder: (context, state, child) => LogisticPhotoCategoryShellBuilder(child: child),
              ),

              ShellRoute(
                routes: [
                  GoRoute(
                    path: 'logistic/invoice',
                    builder: (context, state) => const LogisticInvoicesScreen(),
                    redirect: _requirePermission(UserPermissionConstants.viewLogisticInvoices),
                    routes: [
                      GoRoute(
                        path: 'create',
                        builder: (context, state) => const CreateLogisticInvoiceScreen(),
                        redirect: _requirePermission(UserPermissionConstants.addLogisticInvoices),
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
                        redirect: _requirePermission(UserPermissionConstants.editLogisticInvoices),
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
                        redirect: _requirePermission(UserPermissionConstants.generateLogisticInvoices),
                      ),
                    ],
                  ),
                ],
                builder: (context, state, child) => LogisticInvoicesShellBuilder(child: child),
              ),

              /*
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
              */
              ShellRoute(
                routes: [
                  GoRoute(
                    path: 'logistic/pricing',
                    builder: (context, state) => const LogisticCustomerInvoiceScreen(),
                    redirect: _requirePermission(UserPermissionConstants.viewLogisticPricing),
                    routes: [
                      GoRoute(
                        path: 'create',
                        builder: (context, state) => const ManageLogisticCustomerInvoiceScreen(),
                        redirect: _requirePermission(UserPermissionConstants.addLogisticPricing),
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
                        redirect: _requirePermission(UserPermissionConstants.editLogisticPricing),
                      ),
                    ],
                  ),
                ],
                builder: (context, state, child) => LogisticCustomerInvoiceShellBuilder(child: child),
              ),

              // shipment routes
              ShellRoute(
                routes: [
                  GoRoute(
                    path: 'shipment/shipment',
                    builder: (context, state) => const ShipmentsScreen(),
                    redirect: _requirePermission(UserPermissionConstants.viewShipment),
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
                        builder: (context, state) => const CreateShipmentScreen(),
                        redirect: _requirePermission(UserPermissionConstants.addShipment),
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
                        redirect: _requirePermission(UserPermissionConstants.editShipment),
                      ),
                    ],
                  ),
                ],
                builder: (context, state, child) => ShipmentsShellBuilder(child: child),
              ),

              ShellRoute(
                routes: [
                  GoRoute(
                    path: 'shipment/shipment-type',
                    builder: (context, state) => const ShipmentTypesScreen(),
                    redirect: _requirePermission(UserPermissionConstants.viewShipmentType),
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
                        builder: (context, state) => const ManageShipmentTypeScreen(),
                        redirect: _requirePermission(UserPermissionConstants.addShipmentType),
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
                        redirect: _requirePermission(UserPermissionConstants.editShipmentType),
                      ),
                    ],
                  ),
                ],
                builder: (context, state, child) => ShipmentTypesShellBuilder(child: child),
              ),

              ShellRoute(
                routes: [
                  GoRoute(
                    path: 'shipment/shipment-company',
                    builder: (context, state) => const ShipmentCompanyScreen(),
                    redirect: _requirePermission(UserPermissionConstants.viewShipmentCompany),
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
                        builder: (context, state) => const ManageShipmentCompanyScreen(),
                        redirect: _requirePermission(UserPermissionConstants.addShipmentCompany),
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
                        redirect: _requirePermission(UserPermissionConstants.editShipmentCompany),
                      ),
                    ],
                  ),
                ],
                builder: (context, state, child) => ShipmentCompaniesShellBuilder(child: child),
              ),

              ShellRoute(
                routes: [
                  GoRoute(
                    path: 'shipment/vehicle-task-type',
                    builder: (context, state) => const ShipmentVehicleTaskTypesScreen(),
                    redirect: _requirePermission(UserPermissionConstants.viewVehicleTaskType),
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
                        builder: (context, state) => const ManageShipmentVehicleTaskTypeScreen(),
                        redirect: _requirePermission(UserPermissionConstants.addVehicleTaskType),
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
                        redirect: _requirePermission(UserPermissionConstants.editVehicleTaskType),
                      ),
                    ],
                  ),
                ],
                builder: (context, state, child) => ShipmentVehicleTaskTypesShellBuilder(child: child),
              ),

              // finance routes
              ShellRoute(
                routes: [
                  GoRoute(
                    path: 'finance/customer-invoice',
                    builder: (context, state) => const FinanceCustomerInvoiceScreen(),
                    redirect: _requirePermission(UserPermissionConstants.viewFinanceCustomerInvoices),
                    routes: [
                      GoRoute(
                        path: 'create',
                        builder: (context, state) => const ManageFinanceCustomerInvoiceScreen(),
                        redirect: _requirePermission(UserPermissionConstants.addFinanceCustomerInvoices),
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
                        redirect: _requirePermission(UserPermissionConstants.generateFinanceCustomerInvoices),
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
                        redirect: _requirePermission(UserPermissionConstants.editFinanceCustomerInvoices),
                      ),
                      GoRoute(
                        path: 'detail-template',
                        builder: (context, state) => const FinanceInvoiceTemplateScreen(),
                        redirect: _requirePermission(UserPermissionConstants.viewFinanceCustomerInvoicesTemplate),
                        routes: [
                          GoRoute(
                            path: 'create',
                            builder: (context, state) => const ManageFinanceInvoiceTemplateScreen(),
                            redirect: _requirePermission(UserPermissionConstants.addFinanceCustomerInvoicesTemplate),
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
                            redirect: _requirePermission(UserPermissionConstants.editFinanceCustomerInvoicesTemplate),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
                builder: (context, state, child) => FinanceCustomerInvoiceShellBuilder(child: child),
              ),
              GoRoute(
                path: 'finance/my-invoice',
                builder: (context, state) => const FinanceMyInvoiceScreen(),
                redirect: _requirePermission(UserPermissionConstants.viewFinanceMyInvoices),
              ),

              // user routes
              ShellRoute(
                routes: [
                  GoRoute(
                    path: 'user/user',
                    builder: (context, state) => const UsersScreen(),
                    redirect: _requirePermission(UserPermissionConstants.viewUsers),
                    routes: [
                      GoRoute(
                        path: 'create',
                        builder: (context, state) => const ManageUserScreen(),
                        redirect: _requirePermission(UserPermissionConstants.addUsers),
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
                        redirect: _requirePermission(UserPermissionConstants.editUsers),
                      ),
                    ],
                  ),
                ],
                builder: (context, state, child) => UsersShellBuilder(child: child),
              ),
              ShellRoute(
                routes: [
                  GoRoute(
                    path: 'user/group',
                    builder: (context, state) => const UserGroupsScreen(),
                    redirect: _requirePermission(UserPermissionConstants.viewGroups),
                    routes: [
                      GoRoute(
                        path: 'create',
                        builder: (context, state) => const ManageGroupScreen(),
                        redirect: _requirePermission(UserPermissionConstants.addGroups),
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
                        redirect: _requirePermission(UserPermissionConstants.editGroups),
                      ),
                    ],
                  ),
                ],
                builder: (context, state, child) => GroupsShellBuilder(child: child),
              ),

              // profile routes
              GoRoute(
                path: 'profile',
                builder: (context, state) => const ProfileScreen(),
                redirect: _requirePermission(UserPermissionConstants.updateProfile),
              ),
              GoRoute(path: 'settings', builder: (context, state) => const SettingsScreen()),
            ],
          ),
        ],
        builder: (context, state, child) {
          return MainRouteShell(child: child);
        },
      ),
      GoRoute(
        path: '/customer',
        builder: (context, state) => const CustomerScreen(),
        redirect: (context, state) {
          if (!_userAuthorized) return '/auth';

          // bool isCustomer = context.read<UserProfileBloc>().state.data?.isCustomer ?? true;
          // if (!isCustomer) return '/';

          return null;
        },
        routes: [
          GoRoute(
            path: 'logistic/vehicle',
            builder: (context, state) => const LogisticVehicleListScreen(),
            redirect: _requirePermission(UserPermissionConstants.viewLogisticVehicles),
            routes: [
              GoRoute(
                path: 'view/:id',
                builder: (context, state) {
                  final id = state.pathParameters['id'].toInt();
                  LogisticVehicleData? vehicleData;
                  if (state.extra case {'vehicle': LogisticVehicleData data}) {
                    vehicleData = data;
                  }
                  return VehicleInfoScreen(id: id, vehicleData: vehicleData);
                },
              ),
            ],
          ),
          GoRoute(
            path: 'logistic/destination',
            builder: (context, state) => const LogisticDestinationListScreen(),
            redirect: _requirePermission(UserPermissionConstants.viewLogisticDestinations),
          ),
          GoRoute(
            path: 'logistic/delivery-status',
            builder: (context, state) => const LogisticDeliveryStatusListScreen(),
            redirect: _requirePermission(UserPermissionConstants.viewLogisticDeliveryStatus),
          ),
          GoRoute(
            path: 'logistic/vehicle-photo-category',
            builder: (context, state) => const LogisticPhotoCategoryListScreen(),
            redirect: _requirePermission(UserPermissionConstants.viewLogisticVehiclePhotoCategory),
          ),
          GoRoute(
            path: 'logistic/invoice',
            builder: (context, state) => const LogisticInvoiceListScreen(),
            redirect: _requirePermission(UserPermissionConstants.viewLogisticInvoices),
          ),
          GoRoute(
            path: 'logistic/pricing',
            builder: (context, state) => const LogisticCustomerInvoiceListScreen(),
            redirect: _requirePermission(UserPermissionConstants.viewLogisticPricing),
          ),

          GoRoute(
            path: 'shipment/shipment',
            builder: (context, state) => const ShipmentListScreen(),
            redirect: _requirePermission(UserPermissionConstants.viewShipment),
          ),
          GoRoute(
            path: 'shipment/shipment-type',
            builder: (context, state) => const ShipmentTypeListScreen(),
            redirect: _requirePermission(UserPermissionConstants.viewShipmentType),
          ),
          GoRoute(
            path: 'shipment/shipment-company',
            builder: (context, state) => const ShipmentCompanyListScreen(),
            redirect: _requirePermission(UserPermissionConstants.viewShipmentCompany),
          ),
          GoRoute(
            path: 'shipment/vehicle-task-type',
            builder: (context, state) => const VehicleTaskTypeListScreen(),
            redirect: _requirePermission(UserPermissionConstants.viewVehicleTaskType),
          ),
          GoRoute(
            path: 'finance/customer-invoice',
            builder: (context, state) => const FinanceCustomerInvoicesListScreen(),
            redirect: _requirePermission(UserPermissionConstants.viewFinanceCustomerInvoices),
          ),
          GoRoute(
            path: 'finance/my-invoice',
            builder: (context, state) => const FinanceMyInvoicesListScreen(),
            redirect: _requirePermission(UserPermissionConstants.viewFinanceMyInvoices),
          ),
          GoRoute(
            path: 'user/user',
            builder: (context, state) => const UsersListScreen(),
            redirect: _requirePermission(UserPermissionConstants.viewUsers),
          ),
          GoRoute(
            path: 'user/group',
            builder: (context, state) => const GroupsListScreen(),
            redirect: _requirePermission(UserPermissionConstants.viewGroups),
          ),
        ],
      ),
    ],
  );
}
