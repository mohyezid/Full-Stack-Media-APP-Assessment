// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/theme_constants.dart';
import '../../domain/entities/media_file.dart';

class AudioPlayerWidget extends StatefulWidget {
  final MediaFile mediaFile;

  const AudioPlayerWidget({super.key, required this.mediaFile});

  @override
  State<AudioPlayerWidget> createState() => _AudioPlayerWidgetState();
}

class _AudioPlayerWidgetState extends State<AudioPlayerWidget>
    with TickerProviderStateMixin {
  late AudioPlayer _audioPlayer;
  bool _isPlaying = false;
  bool _isLoading = true;
  String? _errorMessage;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _initAudioPlayer();
  }

  Future<void> _initAudioPlayer() async {
    _audioPlayer = AudioPlayer();

    try {
      final audioUrl = _getAudioUrl(widget.mediaFile);
      await _audioPlayer.setUrl(audioUrl);

      // Listen to player state changes
      _audioPlayer.playerStateStream.listen((state) {
        if (mounted) {
          setState(() {
            _isPlaying = state.playing;
            _isLoading = state.processingState == ProcessingState.loading;

            // Reset to play state when audio finishes
            if (state.processingState == ProcessingState.completed) {
              _isPlaying = false;
              // Reset the player to beginning so it can be played again
              _audioPlayer.seek(Duration.zero);
            }
          });

          // Control animation based on playing state
          if (state.playing && !_animationController.isAnimating) {
            _animationController.repeat();
          } else if (!state.playing && _animationController.isAnimating) {
            _animationController.stop();
          }
        }
      });

      // Removed duration listener since we removed duration display

      // Removed position tracking since we removed seek functionality

      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Failed to load audio: $e';
        });
      }
    }
  }

  String _getAudioUrl(MediaFile mediaFile) {
    if (mediaFile.fileUrl.isNotEmpty) {
      return mediaFile.fileUrl;
    } else {
      // Construct URL from base URL and file name
      return '${AppConstants.mediaBaseUrl}/media/${mediaFile.fileName}';
    }
  }

  Future<void> _playPause() async {
    try {
      if (_isPlaying) {
        await _audioPlayer.pause();
      } else {
        await _audioPlayer.play();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Failed to play/pause: $e';
        });
      }
    }
  }

  // Removed seek functionality as requested

  // Removed _formatDuration method since we removed duration display

  @override
  void dispose() {
    // Stop playing and dispose audio player
    _audioPlayer.stop();
    _audioPlayer.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: ThemeConstants.surfaceColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(ThemeConstants.borderRadiusLarge),
      ),
      child: Container(
        padding: const EdgeInsets.all(ThemeConstants.paddingLarge),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Row(
              children: [
                Icon(
                  Icons.audio_file,
                  color: ThemeConstants.primaryColor,
                  size: 24,
                ),
                const SizedBox(width: ThemeConstants.spacingS),
                Expanded(
                  child: Text(
                    widget.mediaFile.fileName,
                    style: ThemeConstants.bodyMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),

            const SizedBox(height: ThemeConstants.spacingL),

            // Error message
            if (_errorMessage != null)
              Container(
                padding: const EdgeInsets.all(ThemeConstants.spacingM),
                margin: const EdgeInsets.only(bottom: ThemeConstants.spacingM),
                decoration: BoxDecoration(
                  color: ThemeConstants.errorColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(
                    ThemeConstants.borderRadiusMedium,
                  ),
                  border: Border.all(color: ThemeConstants.errorColor),
                ),
                child: Text(
                  _errorMessage!,
                  style: ThemeConstants.bodySmall.copyWith(
                    color: ThemeConstants.errorColor,
                  ),
                ),
              ),

            // Audio controls
            if (!_isLoading && _errorMessage == null) ...[
              // Removed duration display as requested

              // Sound animation when playing
              if (_isPlaying)
                Container(
                  padding: const EdgeInsets.all(ThemeConstants.spacingM),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      return AnimatedBuilder(
                        animation: _animationController,
                        builder: (context, child) {
                          final animationValue =
                              (_animationController.value + (index * 0.2)) %
                              1.0;
                          final height =
                              20 + (index * 4) + (animationValue * 10);

                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.symmetric(horizontal: 2),
                            width: 4,
                            height: height,
                            decoration: BoxDecoration(
                              color: ThemeConstants.primaryColor,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          );
                        },
                      );
                    }),
                  ),
                ),

              const SizedBox(height: ThemeConstants.spacingM),

              // Play/Pause button
              Container(
                width: double.infinity,
                margin: const EdgeInsets.symmetric(
                  vertical: ThemeConstants.spacingM,
                ),
                child: ElevatedButton(
                  onPressed: _playPause,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ThemeConstants.primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: ThemeConstants.spacingL,
                      vertical: ThemeConstants.spacingM,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        ThemeConstants.borderRadiusMedium,
                      ),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _isPlaying ? Icons.pause : Icons.play_arrow,
                        size: 20,
                        color: Colors.white,
                      ),
                      const SizedBox(width: ThemeConstants.spacingS),
                      Text(
                        _isPlaying ? 'Pause' : 'Play',
                        style: ThemeConstants.bodyMedium.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ] else if (_isLoading) ...[
              // Loading indicator
              const SizedBox(height: ThemeConstants.spacingL),
              const CircularProgressIndicator(),
              const SizedBox(height: ThemeConstants.spacingM),
              Text(
                'Loading audio...',
                style: ThemeConstants.bodyMedium.copyWith(
                  color: ThemeConstants.textSecondaryColor,
                ),
              ),
            ],

            const SizedBox(height: ThemeConstants.spacingL),

            // File info
            Container(
              padding: const EdgeInsets.all(ThemeConstants.spacingM),
              decoration: BoxDecoration(
                color: ThemeConstants.surfaceColor,
                borderRadius: BorderRadius.circular(
                  ThemeConstants.borderRadiusMedium,
                ),
                border: Border.all(color: ThemeConstants.borderColor),
              ),
              child: Column(
                children: [
                  _buildInfoRow(
                    'File Size',
                    widget.mediaFile.formattedFileSize,
                  ),
                  if (widget.mediaFile.duration != null)
                    _buildInfoRow(
                      'Duration',
                      widget.mediaFile.formattedDuration,
                    ),
                  _buildInfoRow('Type', widget.mediaFile.mimeType),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: ThemeConstants.spacingXS),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: ThemeConstants.bodySmall.copyWith(
              color: ThemeConstants.textSecondaryColor,
            ),
          ),
          Text(
            value,
            style: ThemeConstants.bodySmall.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
