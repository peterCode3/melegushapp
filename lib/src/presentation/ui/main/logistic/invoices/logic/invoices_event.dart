import 'package:flutter/foundation.dart';

@immutable
sealed class LogisticInvoicesEvent {
  const LogisticInvoicesEvent();
}

class LogisticInvoicesFetch extends LogisticInvoicesEvent {
  const LogisticInvoicesFetch();
}

class LogisticsInvoicesNextPage extends LogisticInvoicesEvent {
  const LogisticsInvoicesNextPage();
}

class LogisticsInvoicesPreviousPage extends LogisticInvoicesEvent {
  const LogisticsInvoicesPreviousPage();
}

class LogisticsInvoicesPageChanged extends LogisticInvoicesEvent {
  const LogisticsInvoicesPageChanged({required this.page});

  final int page;
}

class LogisticInvoicesSearchQueryChanged extends LogisticInvoicesEvent {
  const LogisticInvoicesSearchQueryChanged({required this.query});

  final String query;
}

class LogisticInvoicesRefresh extends LogisticInvoicesEvent {
  const LogisticInvoicesRefresh();
}

class LogisticInvoicesDeleted extends LogisticInvoicesEvent {
  const LogisticInvoicesDeleted(this.id);

  final int id;
}
