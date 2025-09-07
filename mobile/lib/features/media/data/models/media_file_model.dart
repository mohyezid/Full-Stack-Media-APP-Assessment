import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/media_file.dart';

part 'media_file_model.g.dart';

@JsonSerializable()
class MediaFileModel extends Equatable {
  final String id;
  @JsonKey(name: 'user_id', defaultValue: '')
  final String userId;
  @JsonKey(name: 'file_name')
  final String fileName;
  @JsonKey(name: 'file', defaultValue: '')
  final String fileUrl;
  @JsonKey(name: 'file_type')
  final MediaType fileType;
  @JsonKey(name: 'mime_type')
  final String mimeType;
  @JsonKey(name: 'file_size')
  final int fileSize;
  final Duration? duration;
  final int? width;
  final int? height;
  @JsonKey(name: 'is_public')
  final bool isPublic;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'updated_at', defaultValue: null)
  final DateTime? updatedAt;

  const MediaFileModel({
    required this.id,
    required this.userId,
    required this.fileName,
    required this.fileUrl,
    required this.fileType,
    required this.mimeType,
    required this.fileSize,
    this.duration,
    this.width,
    this.height,
    required this.isPublic,
    required this.createdAt,
    this.updatedAt,
  });

  factory MediaFileModel.fromJson(Map<String, dynamic> json) =>
      _$MediaFileModelFromJson(json);

  Map<String, dynamic> toJson() => _$MediaFileModelToJson(this);

  MediaFile toEntity() {
    // Construct full URL if fileUrl is empty (from GET response)
    String fullFileUrl = fileUrl;
    if (fileUrl.isEmpty) {
      // For GET response, construct URL from base URL and created_at date
      final year = createdAt.year;
      final month = createdAt.month.toString().padLeft(2, '0');
      final day = createdAt.day.toString().padLeft(2, '0');
      fullFileUrl =
          '${AppConstants.mediaBaseUrl}/media/$year/$month/$day/$fileName';
    } else if (!fileUrl.startsWith('http')) {
      // For upload response, prepend base URL if it's a relative path
      fullFileUrl = '${AppConstants.mediaBaseUrl}$fileUrl';
    }

    return MediaFile(
      id: id,
      userId: userId,
      fileName: fileName,
      fileUrl: fullFileUrl,
      fileType: fileType,
      mimeType: mimeType,
      fileSize: fileSize,
      duration: duration,
      width: width,
      height: height,
      isPublic: isPublic,
      createdAt: createdAt,
      updatedAt: updatedAt ?? createdAt, // Use createdAt as fallback
    );
  }

  @override
  List<Object?> get props => [
    id,
    userId,
    fileName,
    fileUrl,
    fileType,
    mimeType,
    fileSize,
    duration,
    width,
    height,
    isPublic,
    createdAt,
    updatedAt,
  ];
}
