// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../../../../core/constants/theme_constants.dart';

class UploadProgressBar extends StatelessWidget {
  final String fileName;
  final double progress;
  final VoidCallback? onCancel;

  const UploadProgressBar({
    super.key,
    required this.fileName,
    required this.progress,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: ThemeConstants.paddingMedium,
        vertical: ThemeConstants.paddingSmall,
      ),
      decoration: BoxDecoration(
        color: ThemeConstants.surfaceColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(
                Icons.cloud_upload_outlined,
                size: 16,
                color: ThemeConstants.primaryColor,
              ),
              const SizedBox(width: ThemeConstants.spacingS),
              Expanded(
                child: Text(
                  'Uploading $fileName...',
                  style: ThemeConstants.bodySmall.copyWith(
                    color: ThemeConstants.textPrimaryColor,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                '${(progress * 100).toStringAsFixed(1)}%',
                style: ThemeConstants.bodySmall.copyWith(
                  color: ThemeConstants.primaryColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
              if (onCancel != null) ...[
                const SizedBox(width: ThemeConstants.spacingS),
                GestureDetector(
                  onTap: onCancel,
                  child: Icon(
                    Icons.close,
                    size: 16,
                    color: ThemeConstants.textSecondaryColor,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: ThemeConstants.spacingS),
          Stack(
            children: [
              Container(
                height: 6,
                decoration: BoxDecoration(
                  color: ThemeConstants.borderColor.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 6,
                width:
                    MediaQuery.of(context).size.width *
                    progress *
                    0.85, // Account for padding
                decoration: BoxDecoration(
                  color: ThemeConstants.primaryColor,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
