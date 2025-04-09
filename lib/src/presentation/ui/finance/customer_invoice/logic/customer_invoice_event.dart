import 'package:flutter/foundation.dart';

import 'customer_invoice_state.dart';

@immutable
sealed class FinanceCustomerInvoiceEvent {
  const FinanceCustomerInvoiceEvent();
}

class FinanceCustomerInvoiceFetch extends FinanceCustomerInvoiceEvent {
  const FinanceCustomerInvoiceFetch();
}


class FinanceCustomerInvoiceFilterFetch extends FinanceCustomerInvoiceEvent {
  const FinanceCustomerInvoiceFilterFetch();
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

class FinanceCustomerInvoiceFilterChanged extends FinanceCustomerInvoiceEvent {
  const FinanceCustomerInvoiceFilterChanged({required this.filter});

  final FinanceCustomerInvoiceFilter filter;
}
