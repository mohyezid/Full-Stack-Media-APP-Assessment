import 'package:flutter/material.dart';
import '../../domain/entities/media_file.dart';

class MediaGridItem extends StatelessWidget {
  final MediaFile mediaFile;
  final VoidCallback onTap;

  const MediaGridItem({
    super.key,
    required this.mediaFile,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF2A2A2A),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Media Preview
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                ),
                child: Stack(
                  children: [
                    // Media Content
                    Container(
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        color: Color(0xFF1A1A1A),
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(12),
                          topRight: Radius.circular(12),
                        ),
                      ),
                      child: _buildMediaPreview(),
                    ),

                    // Media Type Badge
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _getMediaTypeColor(),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _getMediaTypeLabel(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),

                    // Play Button for Videos
                    if (mediaFile.fileType == MediaType.video)
                      const Center(
                        child: Icon(
                          Icons.play_circle_filled,
                          size: 40,
                          color: Colors.white,
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // File Info
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    mediaFile.fileName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    mediaFile.formattedFileSize,
                    style: const TextStyle(color: Colors.grey, fontSize: 10),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMediaPreview() {
    switch (mediaFile.fileType) {
      case MediaType.image:
        return ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(12),
            topRight: Radius.circular(12),
          ),
          child: Image.network(
            mediaFile.fileUrl,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return const Center(
                child: Icon(Icons.image, size: 40, color: Colors.grey),
              );
            },
          ),
        );
      case MediaType.video:
        return ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(12),
            topRight: Radius.circular(12),
          ),
          child: Image.network(
            mediaFile.fileUrl, // Thumbnail URL
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return const Center(
                child: Icon(Icons.videocam, size: 40, color: Colors.grey),
              );
            },
          ),
        );
      case MediaType.audio:
        return const Center(
          child: Icon(Icons.music_note, size: 40, color: Colors.grey),
        );
    }
  }

  String _getMediaTypeLabel() {
    switch (mediaFile.fileType) {
      case MediaType.image:
        return 'IMAGE';
      case MediaType.video:
        return 'VIDEO';
      case MediaType.audio:
        return 'AUDIO';
    }
  }

  Color _getMediaTypeColor() {
    switch (mediaFile.fileType) {
      case MediaType.image:
        return const Color(0xFF4CAF50);
      case MediaType.video:
        return const Color(0xFF2196F3);
      case MediaType.audio:
        return const Color(0xFFFF9800);
    }
  }
}
