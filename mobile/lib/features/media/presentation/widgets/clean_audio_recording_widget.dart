import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/audio_recording_bloc.dart';
import '../../../../core/utils/error_parser.dart';

class CleanAudioRecordingWidget extends StatelessWidget {
  final Function(File audioFile) onRecordingSaved;
  final VoidCallback? onCancel;

  const CleanAudioRecordingWidget({
    super.key,
    required this.onRecordingSaved,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AudioRecordingBloc, AudioRecordingBlocState>(
      listener: (context, state) {
        if (state is AudioRecordingError) {
          CustomSnackBar.showError(context, state.message);
        } else if (state is AudioRecordingCompleted) {
          onRecordingSaved(state.audioFile);
        } else if (state is AudioRecordingCancelled) {
          onCancel?.call();
        }
      },
      builder: (context, state) {
        return _AudioRecordingDialog(
          state: state,
          onStart:
              () =>
                  context.read<AudioRecordingBloc>().add(AudioRecordingStart()),
          onStop:
              () =>
                  context.read<AudioRecordingBloc>().add(AudioRecordingStop()),
          onResume:
              () => context.read<AudioRecordingBloc>().add(
                AudioRecordingResume(),
              ),
          onSave:
              () =>
                  context.read<AudioRecordingBloc>().add(AudioRecordingSave()),
          onCancel:
              () => context.read<AudioRecordingBloc>().add(
                AudioRecordingCancel(),
              ),
        );
      },
    );
  }
}

class _AudioRecordingDialog extends StatelessWidget {
  final AudioRecordingBlocState state;
  final VoidCallback onStart;
  final VoidCallback onStop;
  final VoidCallback onResume;
  final VoidCallback onSave;
  final VoidCallback onCancel;

  const _AudioRecordingDialog({
    required this.state,
    required this.onStart,
    required this.onStop,
    required this.onResume,
    required this.onSave,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isSmallScreen = screenSize.width < 400;
    final isVerySmallScreen = screenSize.width < 350;
    final isLandscape = screenSize.width > screenSize.height;

    // Responsive sizing with better constraints
    final dialogWidth =
        isVerySmallScreen
            ? screenSize.width * 0.95
            : isSmallScreen
            ? screenSize.width * 0.9
            : (isLandscape ? screenSize.width * 0.5 : screenSize.width * 0.75);

    final padding =
        isVerySmallScreen
            ? 16.0
            : isSmallScreen
            ? 20.0
            : 32.0;
    final titleFontSize =
        isVerySmallScreen
            ? 18.0
            : isSmallScreen
            ? 20.0
            : 24.0;
    final timerFontSize =
        isVerySmallScreen
            ? 28.0
            : isSmallScreen
            ? 32.0
            : 48.0;
    final spacing =
        isVerySmallScreen
            ? 16.0
            : isSmallScreen
            ? 20.0
            : 32.0;

    return Dialog(
      backgroundColor: const Color(0xFF2A2A2A),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      insetPadding: EdgeInsets.symmetric(
        horizontal: isVerySmallScreen ? 8.0 : 16.0,
        vertical: 24.0,
      ),
      child: Container(
        width: dialogWidth,
        constraints: BoxConstraints(
          maxWidth: isSmallScreen ? double.infinity : 500,
          maxHeight: screenSize.height * 0.8,
          minWidth: isVerySmallScreen ? 280 : 320,
        ),
        padding: EdgeInsets.all(padding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Title
            Text(
              'Audio Recording',
              style: TextStyle(
                color: Colors.white,
                fontSize: titleFontSize,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: spacing),

            if (state is AudioRecordingLoading) ...[
              const CircularProgressIndicator(color: Color(0xFF4CAF50)),
              SizedBox(height: spacing * 0.5),
              Text(
                'Initializing recorder...',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: isSmallScreen ? 14.0 : 16.0,
                ),
              ),
            ] else ...[
              // Recording indicator
              _buildRecordingIndicator(state, isVerySmallScreen, isSmallScreen),
              SizedBox(height: spacing),

              // Timer
              Text(
                _getFormattedDuration(state),
                style: TextStyle(
                  color: const Color(0xFFE53E3E),
                  fontSize: timerFontSize,
                  fontWeight: FontWeight.bold,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              SizedBox(height: spacing),

              // Control buttons
              _buildControlButtons(
                state,
                isSmallScreen,
                isVerySmallScreen,
                isLandscape,
                spacing,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRecordingIndicator(
    AudioRecordingBlocState state,
    bool isVerySmallScreen,
    bool isSmallScreen,
  ) {
    final isRecording = state is AudioRecordingInProgress;
    final isPaused = state is AudioRecordingPaused;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal:
            isVerySmallScreen
                ? 12
                : isSmallScreen
                ? 16
                : 20,
        vertical:
            isVerySmallScreen
                ? 8
                : isSmallScreen
                ? 10
                : 12,
      ),
      decoration: BoxDecoration(
        color:
            isRecording
                ? const Color(0xFFE53E3E)
                : isPaused
                ? const Color(0xFFFF9800)
                : const Color(0xFF4CAF50),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(
          color:
              isRecording
                  ? const Color(0xFFE53E3E)
                  : isPaused
                  ? const Color(0xFFFF9800)
                  : const Color(0xFF4CAF50),
          width: 2,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isRecording
                ? Icons.mic
                : isPaused
                ? Icons.pause
                : Icons.mic_off,
            color: Colors.white,
            size:
                isVerySmallScreen
                    ? 16
                    : isSmallScreen
                    ? 18
                    : 20,
          ),
          SizedBox(
            width:
                isVerySmallScreen
                    ? 4
                    : isSmallScreen
                    ? 6
                    : 8,
          ),
          Text(
            isRecording
                ? 'Recording...'
                : isPaused
                ? 'Paused'
                : 'Ready',
            style: TextStyle(
              color: Colors.white,
              fontSize:
                  isVerySmallScreen
                      ? 12.0
                      : isSmallScreen
                      ? 14.0
                      : 16.0,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControlButtons(
    AudioRecordingBlocState state,
    bool isSmallScreen,
    bool isVerySmallScreen,
    bool isLandscape,
    double spacing,
  ) {
    final isRecording = state is AudioRecordingInProgress;
    final isPaused = state is AudioRecordingPaused;
    final hasRecording = isPaused || state is AudioRecordingPaused;

    return isSmallScreen || isLandscape
        ? _buildColumnLayout(
          isRecording,
          isPaused,
          hasRecording,
          isVerySmallScreen,
          isSmallScreen,
          spacing,
        )
        : _buildWrapLayout(isRecording, isPaused, hasRecording, isSmallScreen);
  }

  Widget _buildColumnLayout(
    bool isRecording,
    bool isPaused,
    bool hasRecording,
    bool isVerySmallScreen,
    bool isSmallScreen,
    double spacing,
  ) {
    return Column(
      children: [
        // Primary action button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed:
                isRecording
                    ? onStop
                    : isPaused
                    ? onResume
                    : onStart,
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  isRecording
                      ? const Color(0xFFE53E3E)
                      : const Color(0xFF4CAF50),
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(
                horizontal:
                    isVerySmallScreen
                        ? 16
                        : isSmallScreen
                        ? 20
                        : 24,
                vertical:
                    isVerySmallScreen
                        ? 8
                        : isSmallScreen
                        ? 10
                        : 12,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isRecording
                      ? Icons.stop
                      : isPaused
                      ? Icons.play_arrow
                      : Icons.mic,
                  size:
                      isVerySmallScreen
                          ? 16
                          : isSmallScreen
                          ? 18
                          : 20,
                ),
                SizedBox(
                  width:
                      isVerySmallScreen
                          ? 4
                          : isSmallScreen
                          ? 6
                          : 8,
                ),
                Flexible(
                  child: Text(
                    isRecording
                        ? 'Stop Recording'
                        : isPaused
                        ? 'Resume Recording'
                        : 'Start Recording',
                    style: TextStyle(
                      fontSize:
                          isVerySmallScreen
                              ? 12.0
                              : isSmallScreen
                              ? 14.0
                              : 16.0,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: spacing * 0.5),
        // Secondary buttons row
        Row(
          children: [
            Expanded(
              child: TextButton(
                onPressed: onCancel,
                child: Text(
                  'Cancel',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize:
                        isVerySmallScreen
                            ? 12.0
                            : isSmallScreen
                            ? 14.0
                            : 16.0,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            SizedBox(width: spacing * 0.5),
            Expanded(
              child: ElevatedButton(
                onPressed: !isRecording && hasRecording ? onSave : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4CAF50),
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(
                    horizontal:
                        isVerySmallScreen
                            ? 12
                            : isSmallScreen
                            ? 16
                            : 20,
                    vertical:
                        isVerySmallScreen
                            ? 8
                            : isSmallScreen
                            ? 10
                            : 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.save,
                      size:
                          isVerySmallScreen
                              ? 14
                              : isSmallScreen
                              ? 16
                              : 18,
                    ),
                    SizedBox(
                      width:
                          isVerySmallScreen
                              ? 2
                              : isSmallScreen
                              ? 4
                              : 6,
                    ),
                    Flexible(
                      child: Text(
                        'Save',
                        style: TextStyle(
                          fontSize:
                              isVerySmallScreen
                                  ? 12.0
                                  : isSmallScreen
                                  ? 14.0
                                  : 16.0,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildWrapLayout(
    bool isRecording,
    bool isPaused,
    bool hasRecording,
    bool isSmallScreen,
  ) {
    return Wrap(
      alignment: WrapAlignment.spaceEvenly,
      spacing: 8.0,
      runSpacing: 8.0,
      children: [
        TextButton(
          onPressed: onCancel,
          child: Text(
            'Cancel',
            style: TextStyle(
              color: Colors.grey,
              fontSize: isSmallScreen ? 14.0 : 16.0,
            ),
          ),
        ),
        ElevatedButton(
          onPressed:
              isRecording
                  ? onStop
                  : isPaused
                  ? onResume
                  : onStart,
          style: ElevatedButton.styleFrom(
            backgroundColor:
                isRecording ? const Color(0xFFE53E3E) : const Color(0xFF4CAF50),
            foregroundColor: Colors.white,
            padding: EdgeInsets.symmetric(
              horizontal: isSmallScreen ? 16 : 24,
              vertical: isSmallScreen ? 8 : 12,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isRecording
                    ? Icons.stop
                    : isPaused
                    ? Icons.play_arrow
                    : Icons.mic,
                size: isSmallScreen ? 18 : 20,
              ),
              SizedBox(width: isSmallScreen ? 4 : 8),
              Text(
                isRecording
                    ? 'Stop'
                    : isPaused
                    ? 'Resume'
                    : 'Start',
                style: TextStyle(
                  fontSize: isSmallScreen ? 14.0 : 16.0,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        ElevatedButton(
          onPressed: !isRecording && hasRecording ? onSave : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF4CAF50),
            foregroundColor: Colors.white,
            padding: EdgeInsets.symmetric(
              horizontal: isSmallScreen ? 16 : 24,
              vertical: isSmallScreen ? 8 : 12,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.save, size: isSmallScreen ? 18 : 20),
              SizedBox(width: isSmallScreen ? 4 : 8),
              Text(
                'Save',
                style: TextStyle(
                  fontSize: isSmallScreen ? 14.0 : 16.0,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _getFormattedDuration(AudioRecordingBlocState state) {
    int duration = 0;

    if (state is AudioRecordingReady) {
      duration = state.recording.duration;
    } else if (state is AudioRecordingInProgress) {
      duration = state.recording.duration;
    } else if (state is AudioRecordingPaused) {
      duration = state.recording.duration;
    }

    final minutes = duration ~/ 60;
    final seconds = duration % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}
