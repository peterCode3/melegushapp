import 'package:flutter/foundation.dart';

import 'my_invoice_state.dart';

@immutable
sealed class FinanceInvoiceEvent {
  const FinanceInvoiceEvent();
}

class FinanceInvoiceFetch extends FinanceInvoiceEvent {
  const FinanceInvoiceFetch();
}

class FinancesInvoiceNextPage extends FinanceInvoiceEvent {
  const FinancesInvoiceNextPage();
}

class FinancesInvoicePreviousPage extends FinanceInvoiceEvent {
  const FinancesInvoicePreviousPage();
}

class FinancesInvoicePageChanged extends FinanceInvoiceEvent {
  const FinancesInvoicePageChanged({required this.page});

  final int page;
}

class FinanceInvoiceSearchQueryChanged extends FinanceInvoiceEvent {
  const FinanceInvoiceSearchQueryChanged({required this.query});

  final String query;
}

class FinanceInvoiceRefresh extends FinanceInvoiceEvent {
  const FinanceInvoiceRefresh();
}

class FinanceInvoiceFilterChanged extends FinanceInvoiceEvent {
  const FinanceInvoiceFilterChanged({required this.filter});

  final FinanceInvoiceFilter filter;
}
