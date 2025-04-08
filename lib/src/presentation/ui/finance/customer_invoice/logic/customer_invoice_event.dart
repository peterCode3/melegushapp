import 'package:flutter/foundation.dart';

@immutable
sealed class FinanceCustomerInvoiceEvent {
  const FinanceCustomerInvoiceEvent();
}

class FinanceCustomerInvoiceFetch extends FinanceCustomerInvoiceEvent {
  const FinanceCustomerInvoiceFetch();
}

class FinancesCustomerInvoiceNextPage extends FinanceCustomerInvoiceEvent {
  const FinancesCustomerInvoiceNextPage();
}

class FinancesCustomerInvoicePreviousPage extends FinanceCustomerInvoiceEvent {
  const FinancesCustomerInvoicePreviousPage();
}

class FinancesCustomerInvoicePageChanged extends FinanceCustomerInvoiceEvent {
  const FinancesCustomerInvoicePageChanged({required this.page});

  final int page;
}

class FinanceCustomerInvoiceSearchQueryChanged extends FinanceCustomerInvoiceEvent {
  const FinanceCustomerInvoiceSearchQueryChanged({required this.query});

  final String query;
}

class FinanceCustomerInvoiceRefresh extends FinanceCustomerInvoiceEvent {
  const FinanceCustomerInvoiceRefresh();
}

class FinanceCustomerInvoiceDelete extends FinanceCustomerInvoiceEvent {
  const FinanceCustomerInvoiceDelete(this.id);

  final int id;
}