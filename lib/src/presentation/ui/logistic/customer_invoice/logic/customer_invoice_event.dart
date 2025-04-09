import 'package:flutter/foundation.dart';

@immutable
sealed class LogisticCustomerInvoiceEvent {
  const LogisticCustomerInvoiceEvent();
}

class LogisticCustomerInvoiceFetch extends LogisticCustomerInvoiceEvent {
  const LogisticCustomerInvoiceFetch();
}

class LogisticsCustomerInvoiceNextPage extends LogisticCustomerInvoiceEvent {
  const LogisticsCustomerInvoiceNextPage();
}

class LogisticsCustomerInvoicePreviousPage extends LogisticCustomerInvoiceEvent {
  const LogisticsCustomerInvoicePreviousPage();
}

class LogisticsCustomerInvoicePageChanged extends LogisticCustomerInvoiceEvent {
  const LogisticsCustomerInvoicePageChanged({required this.page});

  final int page;
}

class LogisticCustomerInvoiceSearchQueryChanged extends LogisticCustomerInvoiceEvent {
  const LogisticCustomerInvoiceSearchQueryChanged({required this.query});

  final String query;
}

class LogisticCustomerInvoiceRefresh extends LogisticCustomerInvoiceEvent {
  const LogisticCustomerInvoiceRefresh();
}

class LogisticCustomerInvoiceDeleted extends LogisticCustomerInvoiceEvent {
  const LogisticCustomerInvoiceDeleted(this.id);

  final int id;
}