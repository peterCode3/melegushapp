import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'localization_model.g.dart';

@JsonSerializable()
class LocalizedValue extends Equatable {
  const LocalizedValue({required this.en, required this.ru});

  factory LocalizedValue.fromJson(Map<String, dynamic> json) => _$LocalizedValueFromJson(json);

  final String en;
  final String? ru;

  @override
  List<Object?> get props => [en, ru];

  Map<String, dynamic> toJson() => _$LocalizedValueToJson(this);

  String byLocale(String languageCode) {
    return switch (languageCode) {
      'en' => en,
      'ru' => ru ?? en,
      _ => en,
    };
  }
}
