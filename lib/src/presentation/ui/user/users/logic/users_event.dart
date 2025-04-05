import 'package:flutter/foundation.dart';

@immutable
sealed class UsersEvent {
  const UsersEvent();
}

class UsersFetch extends UsersEvent {
  const UsersFetch();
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
