import 'package:json_annotation/json_annotation.dart';
import 'package:melegush/src/core/base/base_entity.dart';

part 'file_attachment_model.g.dart';

@JsonSerializable()
final class FileAttachment extends BaseEntity {
  const FileAttachment({
    required super.id,
    required this.file,
    required this.name,
    required this.type,
  });

  factory FileAttachment.fromJson(Map<String, dynamic> json) => _$FileAttachmentFromJson(json);

  final String file;
  final String name;
  final String type;

  @override
  List<Object?> get props => [id, file, name, type];

  Map<String, dynamic> toJson() => _$FileAttachmentToJson(this);
}
