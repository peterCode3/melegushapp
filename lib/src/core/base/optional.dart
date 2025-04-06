import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

@immutable
final class Optional<T extends Object> extends Equatable {
  const Optional([this._value]);

  const Optional.empty() : _value = null;

  final T? _value;

  @override
  List<Object?> get props => [_value];

  T? get value => _value;

  bool get hasValue => _value != null;
}
