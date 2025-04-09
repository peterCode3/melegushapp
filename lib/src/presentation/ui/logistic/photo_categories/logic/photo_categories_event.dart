import 'package:flutter/foundation.dart';

@immutable
sealed class LogisticPhotoCategoriesEvent {
  const LogisticPhotoCategoriesEvent();
}

class LogisticPhotoCategoriesFetch extends LogisticPhotoCategoriesEvent {
  const LogisticPhotoCategoriesFetch();
}

class LogisticsPhotoCategoriesNextPage extends LogisticPhotoCategoriesEvent {
  const LogisticsPhotoCategoriesNextPage();
}

class LogisticsPhotoCategoriesPreviousPage extends LogisticPhotoCategoriesEvent {
  const LogisticsPhotoCategoriesPreviousPage();
}

class LogisticsPhotoCategoriesPageChanged extends LogisticPhotoCategoriesEvent {
  const LogisticsPhotoCategoriesPageChanged({required this.page});

  final int page;
}

class LogisticPhotoCategoriesSearchQueryChanged extends LogisticPhotoCategoriesEvent {
  const LogisticPhotoCategoriesSearchQueryChanged({required this.query});

  final String query;
}

class LogisticPhotoCategoriesRefresh extends LogisticPhotoCategoriesEvent {
  const LogisticPhotoCategoriesRefresh();
}
class LogisticPhotoCategoriesDeleted extends LogisticPhotoCategoriesEvent {
  const LogisticPhotoCategoriesDeleted(this.id);

  final int id;
}
