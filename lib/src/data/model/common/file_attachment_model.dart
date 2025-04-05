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
    required this.thumb,
    required this.fileSize,
  });

  factory FileAttachment.fromJson(Map<String, dynamic> json) => _$FileAttachmentFromJson(json);

  final String file;
  final String name;
  final String type;
  final String? thumb;
  final int? fileSize;

  @override
  List<Object?> get props => [id, file, name, type, thumb, fileSize];

  Map<String, dynamic> toJson() => _$FileAttachmentToJson(this);
}
