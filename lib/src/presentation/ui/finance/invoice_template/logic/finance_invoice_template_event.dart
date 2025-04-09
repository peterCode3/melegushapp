import 'package:flutter/foundation.dart';

@immutable
sealed class FinanceInvoiceTemplateEvent {
  const FinanceInvoiceTemplateEvent();
}

class FinanceInvoiceTemplateFetch extends FinanceInvoiceTemplateEvent {
  const FinanceInvoiceTemplateFetch();
}

class FinanceInvoiceTemplateNextPage extends FinanceInvoiceTemplateEvent {
  const FinanceInvoiceTemplateNextPage();
}

class FinanceInvoiceTemplatePreviousPage extends FinanceInvoiceTemplateEvent {
  const FinanceInvoiceTemplatePreviousPage();
}

class FinanceInvoiceTemplatePageChanged extends FinanceInvoiceTemplateEvent {
  const FinanceInvoiceTemplatePageChanged({required this.page});

  final int page;
}

class FinanceInvoiceTemplateSearchQueryChanged extends FinanceInvoiceTemplateEvent {
  const FinanceInvoiceTemplateSearchQueryChanged({required this.query});

  final String query;
}

class FinanceInvoiceTemplateRefresh extends FinanceInvoiceTemplateEvent {
  const FinanceInvoiceTemplateRefresh();
}

class FinanceInvoiceTemplateDelete extends FinanceInvoiceTemplateEvent {
  const FinanceInvoiceTemplateDelete(this.id);

  final int id;
}
