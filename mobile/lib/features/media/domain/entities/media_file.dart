import 'package:equatable/equatable.dart';

enum MediaType { image, video, audio }

class MediaFile extends Equatable {
  final String id;
  final String userId;
  final String fileName;
  final String fileUrl;
  final MediaType fileType;
  final String mimeType;
  final int fileSize;
  final Duration? duration;
  final int? width;
  final int? height;
  final bool isPublic;
  final DateTime createdAt;
  final DateTime updatedAt;

  const MediaFile({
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
    required this.updatedAt,
  });

  String get fileSizeMB {
    return (fileSize / (1024 * 1024)).toStringAsFixed(2);
  }

  String get formattedDuration {
    if (duration == null) return '';
    final minutes = duration!.inMinutes;
    final seconds = duration!.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  String get formattedFileSize {
    if (fileSize < 1024) {
      return '$fileSize B';
    } else if (fileSize < 1024 * 1024) {
      return '${(fileSize / 1024).toStringAsFixed(1)} KB';
    } else {
      return '${(fileSize / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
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

  MediaFile copyWith({
    String? id,
    String? userId,
    String? fileName,
    String? fileUrl,
    MediaType? fileType,
    String? mimeType,
    int? fileSize,
    Duration? duration,
    int? width,
    int? height,
    bool? isPublic,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MediaFile(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      fileName: fileName ?? this.fileName,
      fileUrl: fileUrl ?? this.fileUrl,
      fileType: fileType ?? this.fileType,
      mimeType: mimeType ?? this.mimeType,
      fileSize: fileSize ?? this.fileSize,
      duration: duration ?? this.duration,
      width: width ?? this.width,
      height: height ?? this.height,
      isPublic: isPublic ?? this.isPublic,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
