import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'localization_model.g.dart';

@JsonSerializable()
class LocalizedValue extends Equatable {
  const LocalizedValue({this.defaultValue = '', this.en = '', this.ru = ''});

  factory LocalizedValue.fromJson(Map<String, dynamic> json) => _$LocalizedValueFromJson(json);

  @JsonKey(name: 'default')
  final String defaultValue;
  final String en;
  final String ru;

  @override
  List<Object?> get props => [defaultValue, en, ru];

  Map<String, dynamic> toJson() => _$LocalizedValueToJson(this);

  String byLocale(String languageCode) {
    return switch (languageCode) {
      'en' => en.isEmpty ? defaultValue : en,
      'ru' => ru.isEmpty ? (en.isEmpty ? defaultValue : en) : ru,
      _ => defaultValue,
    };
  }
}
