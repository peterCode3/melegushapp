import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

@immutable
final class Selectable<T extends Object> extends Equatable {
  const Selectable({required this.selected, required this.data});

  final bool selected;
  final T data;

  @override
  List<Object?> get props => [selected, data];
}
