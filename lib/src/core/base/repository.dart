import 'package:flutter/foundation.dart';

abstract base class BaseRepository {
  @mustCallSuper
  void dispose() {}
}
