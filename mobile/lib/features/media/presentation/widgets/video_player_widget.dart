// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:video_player/video_player.dart';
import '../../../../core/constants/theme_constants.dart';
import '../../domain/entities/media_file.dart';
import '../bloc/video_player_bloc.dart';

class VideoPlayerWidget extends StatefulWidget {
  final MediaFile mediaFile;

  const VideoPlayerWidget({super.key, required this.mediaFile});

  @override
  State<VideoPlayerWidget> createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<VideoPlayerWidget> {
  late VideoPlayerBloc _videoPlayerBloc;

  @override
  void initState() {
    super.initState();
    _videoPlayerBloc = VideoPlayerBloc();

    // Load video when widget initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _videoPlayerBloc.add(LoadVideo(widget.mediaFile));
    });
  }

  @override
  void dispose() {
    // Reset video player when widget is disposed
    _videoPlayerBloc.add(const ResetVideoPlayer());
    _videoPlayerBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _videoPlayerBloc,
      child: BlocListener<VideoPlayerBloc, VideoPlayerState>(
        listener: (context, state) {
          // Handle any side effects here if needed
        },
        child: BlocBuilder<VideoPlayerBloc, VideoPlayerState>(
          builder: (context, state) {
            return Dialog(
              backgroundColor: Colors.transparent,
              insetPadding: EdgeInsets.zero,
              child: Container(
                width: MediaQuery.of(context).size.width,
                height: MediaQuery.of(context).size.height,
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(0),
                ),
                child: Stack(
                  children: [
                    // Video Player Background
                    _buildVideoPlayer(state),

                    // Gradient Overlay for better text visibility
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withOpacity(0.3),
                            Colors.transparent,
                            Colors.transparent,
                            Colors.black.withOpacity(0.5),
                          ],
                          stops: const [0.0, 0.3, 0.7, 1.0],
                        ),
                      ),
                    ),

                    // Header
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: _buildModernHeader(state),
                    ),

                    // Controls
                    if (state is VideoPlayerLoaded &&
                        state.errorMessage == null)
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: _buildModernControls(state),
                      ),

                    // Center Play Button (when paused)
                    if (state is VideoPlayerLoaded &&
                        !state.isPlaying &&
                        state.errorMessage == null)
                      Center(child: _buildCenterPlayButton(state)),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildModernHeader(VideoPlayerState state) {
    return Container(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 16,
        left: 16,
        right: 16,
        bottom: 16,
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.6),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.mediaFile.fileName,
                  style: ThemeConstants.bodyMedium.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (state is VideoPlayerLoaded)
                  Text(
                    'Video Player',
                    style: ThemeConstants.bodySmall.copyWith(
                      color: Colors.white.withOpacity(0.7),
                    ),
                  ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.6),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(Icons.more_vert, color: Colors.white, size: 20),
          ),
        ],
      ),
    );
  }

  Widget _buildVideoPlayer(VideoPlayerState state) {
    if (state is VideoPlayerError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.white),
            const SizedBox(height: ThemeConstants.spacingM),
            Text(
              state.message,
              style: ThemeConstants.bodyMedium.copyWith(color: Colors.white),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    if (state is VideoPlayerLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    if (state is VideoPlayerLoaded) {
      final controller = state.controller;
      if (controller != null && controller.value.isInitialized) {
        return Center(
          child: AspectRatio(
            aspectRatio: controller.value.aspectRatio,
            child: VideoPlayer(controller),
          ),
        );
      } else {
        return Center(
          child: AspectRatio(
            aspectRatio: 16 / 9, // Standard video aspect ratio
            child: Container(
              color: Colors.black,
              child: Center(
                child: Text(
                  'Video loaded successfully',
                  style: ThemeConstants.bodyMedium.copyWith(
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        );
      }
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.videocam_outlined, size: 64, color: Colors.white),
          const SizedBox(height: ThemeConstants.spacingM),
          Text(
            'Loading video...',
            style: ThemeConstants.bodyMedium.copyWith(color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildModernControls(VideoPlayerLoaded state) {
    return Container(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        bottom: MediaQuery.of(context).padding.bottom + 24,
        top: 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Progress Bar with Seek
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 4,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
                activeTrackColor: ThemeConstants.primaryColor,
                inactiveTrackColor: Colors.white.withOpacity(0.3),
                thumbColor: ThemeConstants.primaryColor,
                overlayColor: ThemeConstants.primaryColor.withOpacity(0.2),
              ),
              child: Slider(
                value: state.position.inMilliseconds.toDouble(),
                min: 0,
                max: state.duration.inMilliseconds.toDouble(),
                onChanged: (value) {
                  _videoPlayerBloc.add(
                    SeekVideo(Duration(milliseconds: value.toInt())),
                  );
                },
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Time Display
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _formatDuration(state.position),
                style: ThemeConstants.bodySmall.copyWith(
                  color: Colors.white.withOpacity(0.8),
                ),
              ),
              Text(
                _formatDuration(state.duration),
                style: ThemeConstants.bodySmall.copyWith(
                  color: Colors.white.withOpacity(0.8),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Modern Controls
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Rewind

              // Play/Pause
              GestureDetector(
                onTap: () {
                  if (state.isPlaying) {
                    _videoPlayerBloc.add(const PauseVideo());
                  } else {
                    _videoPlayerBloc.add(const PlayVideo());
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: ThemeConstants.primaryColor,
                    borderRadius: BorderRadius.circular(40),
                  ),
                  child: Icon(
                    _getPlayIcon(state),
                    color: Colors.white,
                    size: 32,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCenterPlayButton(VideoPlayerLoaded state) {
    return GestureDetector(
      onTap: () {
        _videoPlayerBloc.add(const PlayVideo());
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.7),
          borderRadius: BorderRadius.circular(50),
        ),
        child: Icon(_getPlayIcon(state), color: Colors.white, size: 48),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  IconData _getPlayIcon(VideoPlayerLoaded state) {
    if (state.isPlaying) {
      return Icons.pause;
    } else if (state.position >= state.duration &&
        state.duration > Duration.zero) {
      // Video has finished, show replay icon
      return Icons.replay;
    } else {
      return Icons.play_arrow;
    }
  }
}
