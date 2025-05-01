import 'package:flutter/foundation.dart';

@immutable
sealed class UserGroupsEvent {
  const UserGroupsEvent();
}

class UserGroupsFetch extends UserGroupsEvent {
  const UserGroupsFetch();
}

class UserGroupsRefresh extends UserGroupsEvent {
  const UserGroupsRefresh();
}

class UserGroupsSearchQueryChanged extends UserGroupsEvent {
  const UserGroupsSearchQueryChanged({required this.query});

  final String query;
}

class UserGroupsNextPage extends UserGroupsEvent {
  const UserGroupsNextPage();
}

class UserGroupsPreviousPage extends UserGroupsEvent {
  const UserGroupsPreviousPage();
}

class UserGroupsPageChanged extends UserGroupsEvent {
  const UserGroupsPageChanged({required this.page});

  final int page;
}

class UserGroupsDeleted extends UserGroupsEvent {
  const UserGroupsDeleted(this.id);

  final int id;
}
