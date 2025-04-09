import 'package:flutter/foundation.dart';

import 'users_state.dart';

@immutable
sealed class UsersEvent {
  const UsersEvent();
}

class UsersFetch extends UsersEvent {
  const UsersFetch();
}

class UsersFilterFetch extends UsersEvent {
  const UsersFilterFetch();
}

class UsersRefresh extends UsersEvent {
  const UsersRefresh();
}

class UsersNextPage extends UsersEvent {
  const UsersNextPage();
}

class UsersPreviousPage extends UsersEvent {
  const UsersPreviousPage();
}

class UsersPageChanged extends UsersEvent {
  const UsersPageChanged({required this.page});

  final int page;
}

class UsersSearchQueryChanged extends UsersEvent {
  const UsersSearchQueryChanged({required this.query});

  final String query;
}

class UsersFilterChanged extends UsersEvent {
  const UsersFilterChanged({required this.filter});

  final UsersFilter filter;
}

class UsersDeleted extends UsersEvent {
  const UsersDeleted(this.id);

  final int id;
}
