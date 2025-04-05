import 'package:flutter/foundation.dart';

@immutable
sealed class UserGroupsEvent {
  const UserGroupsEvent();
}

class UserGroupsFetch extends UserGroupsEvent {
  const UserGroupsFetch();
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
