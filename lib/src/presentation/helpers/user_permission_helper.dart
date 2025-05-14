import 'package:melegush/src/presentation/logic/user_profile.dart';

typedef UserPermissionChecker = bool Function(String permissionName);

extension UserPermissionExt on UserProfileBloc {
  UserPermissionChecker get permissionChecker {
    final profileData = state.data;

    if (profileData == null) return (permissionName) => false;
    if (profileData.isSuperuser) return (permissionName) => true;

    return (permissionName) {
      final permissionRegex = RegExp('^$permissionName\$', caseSensitive: false);
      return profileData.permissions.any(permissionRegex.hasMatch);
    };
  }
}

abstract interface class UserPermissionConstants {
  static final String updateProfile = 'user.change_profile';

  // Users
  static final String viewUsers = 'user.view_user';
  static final String addUsers = 'user.add_user';
  static final String editUsers = 'user.change_user';
  static final String deleteUsers = 'user.delete_user';

  // Groups
  static final String viewGroups = 'user.view_groupextension';
  static final String addGroups = 'user.add_groupextension';
  static final String editGroups = 'user.change_groupextension';
  static final String deleteGroups = 'user.delete_groupextension';

  // Finance
  static final String viewFinanceCustomerInvoices = 'finance.view_customerinvoice';
  static final String addFinanceCustomerInvoices = 'finance.add_customerinvoice';
  static final String editFinanceCustomerInvoices = 'finance.change_customerinvoice';
  static final String deleteFinanceCustomerInvoices = 'finance.delete_customerinvoice';
  static final String generateFinanceCustomerInvoices = 'finance.generate_customerinvoice';
  static final String viewFinanceCustomerInvoicesTemplate = 'finance.view_customerinvoicedetailtemplate';
  static final String addFinanceCustomerInvoicesTemplate = 'finance.add_customerinvoicedetailtemplate';
  static final String editFinanceCustomerInvoicesTemplate = 'finance.change_customerinvoicedetailtemplate';
  static final String deleteFinanceCustomerInvoicesTemplate = 'finance.delete_customerinvoicedetailtemplate';
  static final String viewFinanceMyInvoices = 'finance.view_my_invoices';

  // Shipment
  static final String viewShipment = 'logistic.view_shipment';
  static final String addShipment = 'logistic.add_shipment';
  static final String editShipment = 'logistic.change_shipment';
  static final String deleteShipment = 'logistic.delete_shipment';
  static final String viewShipmentType = 'logistic.view_shipmenttype';
  static final String addShipmentType = 'logistic.add_shipmenttype';
  static final String editShipmentType = 'logistic.change_shipmenttype';
  static final String deleteShipmentType = 'logistic.delete_shipmenttype';
  static final String viewShipmentCompany = 'logistic.view_shipmentcompany';
  static final String addShipmentCompany = 'logistic.add_shipmentcompany';
  static final String editShipmentCompany = 'logistic.change_shipmentcompany';
  static final String deleteShipmentCompany = 'logistic.delete_shipmentcompany';
  static final String viewVehicleTaskType = 'logistic.view_vehicletasktype';
  static final String addVehicleTaskType = 'logistic.add_vehicletasktype';
  static final String editVehicleTaskType = 'logistic.change_vehicletasktype';
  static final String deleteVehicleTaskType = 'logistic.delete_vehicletasktype';

  // Logistics
  static final String viewLogisticVehicles = 'logistic.view_vehicle';
  static final String addLogisticVehicles = 'logistic.add_vehicle';
  static final String editLogisticVehicles = 'logistic.change_vehicle';
  static final String deleteLogisticVehicles = 'logistic.delete_vehicle';

  static final String viewLogisticDestinations = 'logistic.view_deliverydestination';
  static final String addLogisticDestinations = 'logistic.add_deliverydestination';
  static final String editLogisticDestinations = 'logistic.change_deliverydestination';
  static final String deleteLogisticDestinations = 'logistic.delete_deliverydestination';

  static final String viewLogisticDeliveryStatus = 'logistic.view_deliverystatus';
  static final String addLogisticDeliveryStatus = 'logistic.add_deliverystatus';
  static final String editLogisticDeliveryStatus = 'logistic.change_deliverystatus';
  static final String deleteLogisticDeliveryStatus = 'logistic.delete_deliverystatus';

  static final String viewLogisticVehiclePhotoCategory = 'logistic.view_vehiclephotocategory';
  static final String addLogisticVehiclePhotoCategory = 'logistic.add_vehiclephotocategory';
  static final String editLogisticVehiclePhotoCategory = 'logistic.change_vehiclephotocategory';
  static final String deleteLogisticVehiclePhotoCategory = 'logistic.delete_vehiclephotocategory';

  static final String viewLogisticInvoices = 'logistic.view_invoice';
  static final String addLogisticInvoices = 'logistic.add_invoice';
  static final String editLogisticInvoices = 'logistic.change_invoice';
  static final String deleteLogisticInvoices = 'logistic.delete_invoice';
  static final String generateLogisticInvoices = 'logistic.generate_invoice';

  static final String viewLogisticPricing = 'logistic.view_pricing';
  static final String addLogisticPricing = 'logistic.add_pricing';
  static final String editLogisticPricing = 'logistic.change_pricing';
  static final String deleteLogisticPricing = 'logistic.delete_pricing';

  static final String viewMyTasks = 'logistic.view_my_tasks';
}
