// ignore_for_file: use_build_context_synchronously

import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../../core/utils/error_parser.dart';

class AudioRecordingWidget extends StatefulWidget {
  final Function(File audioFile) onRecordingSaved;
  final VoidCallback? onCancel;

  const AudioRecordingWidget({
    super.key,
    required this.onRecordingSaved,
    this.onCancel,
  });

  @override
  State<AudioRecordingWidget> createState() => _AudioRecordingWidgetState();
}

class _AudioRecordingWidgetState extends State<AudioRecordingWidget> {
  FlutterSoundRecorder? _recorder;
  bool _isRecording = false;
  bool _isInitialized = false;
  bool _isPaused = false;
  String? _recordingPath;
  Timer? _timer;
  int _recordingDuration = 0;
  bool _isLoading = false;
  bool _hasRecording = false;

  @override
  void initState() {
    super.initState();
    _initializeRecorder();
  }

  Future<void> _initializeRecorder() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Request microphone permission
      final status = await Permission.microphone.request();
      if (status != PermissionStatus.granted) {
        CustomSnackBar.showError(
          context,
          'Microphone permission is required to record audio',
        );
        return;
      }

      _recorder = FlutterSoundRecorder();
      await _recorder!.openRecorder();

      setState(() {
        _isInitialized = true;
        _isLoading = false;
      });

      // Don't start recording automatically - wait for user to press start
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      CustomSnackBar.showError(context, 'Failed to initialize recorder: $e');
    }
  }

  Future<void> _startRecording() async {
    if (!_isInitialized || _isRecording) return;

    try {
      if (!_hasRecording) {
        // First time recording - create new file
        final directory = await getTemporaryDirectory();
        final fileName = 'audio_${DateTime.now().millisecondsSinceEpoch}.aac';
        _recordingPath = '${directory.path}/$fileName';
        _recordingDuration = 0;
      }

      await _recorder!.startRecorder(
        toFile: _recordingPath,
        codec: Codec.aacADTS,
      );

      setState(() {
        _isRecording = true;
        _isPaused = false;
        _hasRecording = true;
      });

      // Start timer
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        setState(() {
          _recordingDuration++;
        });
      });
    } catch (e) {
      CustomSnackBar.showError(context, 'Failed to start recording: $e');
    }
  }

  Future<void> _stopRecording() async {
    if (!_isRecording) return;

    try {
      await _recorder!.stopRecorder();
      _timer?.cancel();

      setState(() {
        _isRecording = false;
        _isPaused = true;
      });
    } catch (e) {
      CustomSnackBar.showError(context, 'Failed to stop recording: $e');
    }
  }

  void _saveRecording() async {
    if (_recordingPath == null) return;

    try {
      final file = File(_recordingPath!);
      if (await file.exists()) {
        widget.onRecordingSaved(file);
      } else {
        CustomSnackBar.showError(context, 'Recording file not found');
      }
    } catch (e) {
      CustomSnackBar.showError(context, 'Failed to save recording: $e');
    }
  }

  void _cancelRecording() {
    _timer?.cancel();
    if (_isRecording) {
      _recorder?.stopRecorder();
    }

    // Delete the recording file if it exists
    if (_recordingPath != null) {
      final file = File(_recordingPath!);
      if (file.existsSync()) {
        file.deleteSync();
      }
    }

    widget.onCancel?.call();
  }

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _timer?.cancel();
    if (_isRecording) {
      _recorder?.stopRecorder();
    }
    _recorder?.closeRecorder();
    super.dispose();
  }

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

            if (_isLoading) ...[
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
              Container(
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
                      _isRecording
                          ? const Color(0xFFE53E3E)
                          : _isPaused
                          ? const Color(0xFFFF9800)
                          : const Color(0xFF4CAF50),
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(
                    color:
                        _isRecording
                            ? const Color(0xFFE53E3E)
                            : _isPaused
                            ? const Color(0xFFFF9800)
                            : const Color(0xFF4CAF50),
                    width: 2,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _isRecording
                          ? Icons.mic
                          : _isPaused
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
                      _isRecording
                          ? 'Recording...'
                          : _isPaused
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
              ),
              SizedBox(height: spacing),

              // Timer
              Text(
                _formatDuration(_recordingDuration),
                style: TextStyle(
                  color: const Color(0xFFE53E3E),
                  fontSize: timerFontSize,
                  fontWeight: FontWeight.bold,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              SizedBox(height: spacing),

              // Control buttons - responsive layout
              isSmallScreen || isLandscape
                  ? Column(
                    children: [
                      // Primary action button (Start/Stop/Resume)
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed:
                              _isRecording ? _stopRecording : _startRecording,
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                _isRecording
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
                                _isRecording
                                    ? Icons.stop
                                    : _isPaused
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
                                  _isRecording
                                      ? 'Stop Recording'
                                      : _isPaused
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
                          // Cancel button
                          Expanded(
                            child: TextButton(
                              onPressed: _cancelRecording,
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
                          // Save button
                          Expanded(
                            child: ElevatedButton(
                              onPressed:
                                  !_isRecording && _hasRecording
                                      ? _saveRecording
                                      : null,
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
                  )
                  : Wrap(
                    alignment: WrapAlignment.spaceEvenly,
                    spacing: 8.0,
                    runSpacing: 8.0,
                    children: [
                      // Cancel button
                      TextButton(
                        onPressed: _cancelRecording,
                        child: Text(
                          'Cancel',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: isSmallScreen ? 14.0 : 16.0,
                          ),
                        ),
                      ),

                      // Start/Stop/Resume button
                      ElevatedButton(
                        onPressed:
                            _isRecording ? _stopRecording : _startRecording,
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              _isRecording
                                  ? const Color(0xFFE53E3E)
                                  : const Color(0xFF4CAF50),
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
                              _isRecording
                                  ? Icons.stop
                                  : _isPaused
                                  ? Icons.play_arrow
                                  : Icons.mic,
                              size: isSmallScreen ? 18 : 20,
                            ),
                            SizedBox(width: isSmallScreen ? 4 : 8),
                            Text(
                              _isRecording
                                  ? 'Stop'
                                  : _isPaused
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

                      // Save button
                      ElevatedButton(
                        onPressed:
                            !_isRecording && _hasRecording
                                ? _saveRecording
                                : null,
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
                  ),
            ],
          ],
        ),
      ),
    );
  }
}
