// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../../../../core/constants/theme_constants.dart';
import '../../../../core/constants/app_constants.dart';

class EmptyMediaState extends StatelessWidget {
  final String? message;

  const EmptyMediaState({super.key, this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(
          ThemeConstants.paddingLarge,
        ).copyWith(bottom: 120),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: ThemeConstants.surfaceColor.withOpacity(0.1),
                shape: BoxShape.circle,
                border: Border.all(
                  color: ThemeConstants.borderColor.withOpacity(0.3),
                  width: 2,
                ),
              ),
              child: Icon(
                Icons.cloud_upload_outlined,
                size: 60,
                color: ThemeConstants.textSecondaryColor.withOpacity(0.7),
              ),
            ),
            const SizedBox(height: ThemeConstants.spacingL),

            // Title
            Text(
              'No Media Files Yet',
              style: ThemeConstants.headingMedium.copyWith(
                color: ThemeConstants.textPrimaryColor,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: ThemeConstants.spacingM),

            // Description
            Text(
              message ??
                  'Start uploading your photos, videos, and audio files to see them here.',
              style: ThemeConstants.bodyMedium.copyWith(
                color: ThemeConstants.textSecondaryColor,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: ThemeConstants.spacingL),

            const SizedBox(height: ThemeConstants.spacingL),

            // Tips
            Container(
              padding: const EdgeInsets.all(ThemeConstants.paddingMedium),
              decoration: BoxDecoration(
                color: ThemeConstants.cardColor.withOpacity(0.5),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: ThemeConstants.borderColor.withOpacity(0.3),
                ),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        size: 16,
                        color: ThemeConstants.textSecondaryColor,
                      ),
                      const SizedBox(width: ThemeConstants.spacingS),
                      Text(
                        'Supported Formats & Size Limits',
                        style: ThemeConstants.bodySmall.copyWith(
                          color: ThemeConstants.textSecondaryColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: ThemeConstants.spacingS),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Images: JPEG, PNG, GIF, WebP (max ${(AppConstants.maxImageSize / (1024 * 1024)).toInt()}MB)',
                        style: ThemeConstants.bodySmall.copyWith(
                          color: ThemeConstants.textSecondaryColor,
                        ),
                      ),
                      const SizedBox(height: ThemeConstants.spacingXS),
                      Text(
                        'Videos: MP4, WebM, OGG, AVI, MOV, MKV (max ${(AppConstants.maxVideoSize / (1024 * 1024)).toInt()}MB)',
                        style: ThemeConstants.bodySmall.copyWith(
                          color: ThemeConstants.textSecondaryColor,
                        ),
                      ),
                      const SizedBox(height: ThemeConstants.spacingXS),
                      Text(
                        'Audio: MP3, WAV, OGG, AAC, M4A, FLAC, M4B (max ${(AppConstants.maxAudioSize / (1024 * 1024)).toInt()}MB)',
                        style: ThemeConstants.bodySmall.copyWith(
                          color: ThemeConstants.textSecondaryColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
