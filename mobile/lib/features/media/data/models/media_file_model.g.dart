// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'media_file_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MediaFileModel _$MediaFileModelFromJson(Map<String, dynamic> json) =>
    MediaFileModel(
      id: json['id'] as String,
      userId: json['user_id'] as String? ?? '',
      fileName: json['file_name'] as String,
      fileUrl: json['file'] as String? ?? '',
      fileType: $enumDecode(_$MediaTypeEnumMap, json['file_type']),
      mimeType: json['mime_type'] as String,
      fileSize: (json['file_size'] as num).toInt(),
      duration: json['duration'] == null
          ? null
          : Duration(microseconds: (json['duration'] as num).toInt()),
      width: (json['width'] as num?)?.toInt(),
      height: (json['height'] as num?)?.toInt(),
      isPublic: json['is_public'] as bool,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$MediaFileModelToJson(MediaFileModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'file_name': instance.fileName,
      'file': instance.fileUrl,
      'file_type': _$MediaTypeEnumMap[instance.fileType]!,
      'mime_type': instance.mimeType,
      'file_size': instance.fileSize,
      'duration': instance.duration?.inMicroseconds,
      'width': instance.width,
      'height': instance.height,
      'is_public': instance.isPublic,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
    };

const _$MediaTypeEnumMap = {
  MediaType.image: 'image',
  MediaType.video: 'video',
  MediaType.audio: 'audio',
};
