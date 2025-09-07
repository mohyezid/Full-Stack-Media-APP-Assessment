// ignore_for_file: use_build_context_synchronously

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/media_bloc.dart';
import '../../domain/services/upload_service.dart';
import '../widgets/clean_audio_recording_widget.dart';
import '../bloc/audio_recording_bloc.dart';
import '../../../../core/services/service_container.dart';
import '../../../../core/utils/error_parser.dart';

class UploadPage extends StatefulWidget {
  const UploadPage({super.key});

  @override
  State<UploadPage> createState() => _UploadPageState();
}

class _UploadPageState extends State<UploadPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A1A),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Add Media',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: BlocListener<MediaBloc, MediaState>(
        listener: (context, state) {
          if (state is MediaError) {
            CustomSnackBar.showError(context, state.message);
          } else if (state is MediaUploadSuccess) {
            CustomSnackBar.showSuccess(context, 'File uploaded successfully!');
            Navigator.pop(
              context,
              true,
            ); // Return true to indicate successful upload
          }
        },
        child: BlocBuilder<MediaBloc, MediaState>(
          builder: (context, state) {
            if (state is MediaUploading) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CircularProgressIndicator(color: Color(0xFF4CAF50)),
                    const SizedBox(height: 16),
                    Text(
                      'Uploading ${state.fileName}...',
                      style: const TextStyle(color: Colors.white),
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: state.progress,
                      backgroundColor: Colors.grey[800],
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Color(0xFF4CAF50),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${(state.progress * 100).toStringAsFixed(1)}%',
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              );
            }

            return Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Image Option
                  _buildMediaOption(
                    icon: Icons.image,
                    title: 'Image',
                    subtitle: 'Photos and pictures',
                    color: const Color(0xFF4CAF50),
                    onTap: () => _showMediaSourceOptions('image'),
                  ),
                  const SizedBox(height: 20),

                  // Video Option
                  _buildMediaOption(
                    icon: Icons.videocam,
                    title: 'Video',
                    subtitle: 'Video files and recordings',
                    color: const Color(0xFF2196F3),
                    onTap: () => _showMediaSourceOptions('video'),
                  ),
                  const SizedBox(height: 20),

                  // Audio Option
                  _buildMediaOption(
                    icon: Icons.audiotrack,
                    title: 'Audio',
                    subtitle: 'Music and sound files',
                    color: const Color(0xFFFF9800),
                    onTap: () => _showMediaSourceOptions('audio'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildMediaOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: const Color(0xFF2A2A2A),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color, width: 2),
        ),
        child: Column(
          children: [
            Icon(icon, size: 48, color: color),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(color: Colors.grey, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  void _showMediaSourceOptions(String mediaType) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF2A2A2A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder:
          (context) => Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[600],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  mediaType == 'audio'
                      ? 'Choose Audio Source'
                      : 'Choose ${mediaType.toUpperCase()} source',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    // First Option (Camera/Record)
                    Expanded(
                      child: _buildSourceCard(
                        icon:
                            mediaType == 'audio' ? Icons.mic : Icons.camera_alt,
                        title: mediaType == 'audio' ? 'Record' : 'Camera',
                        subtitle:
                            mediaType == 'audio'
                                ? 'Record new audio'
                                : 'Take new',
                        onTap: () {
                          Navigator.pop(context);
                          _pickFromCamera(mediaType);
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Second Option (Gallery/From File)
                    Expanded(
                      child: _buildSourceCard(
                        icon:
                            mediaType == 'audio'
                                ? Icons.folder
                                : Icons.photo_library,
                        title: mediaType == 'audio' ? 'From File' : 'Gallery',
                        subtitle:
                            mediaType == 'audio'
                                ? 'Choose audio file'
                                : 'Choose existing',
                        onTap: () {
                          Navigator.pop(context);
                          _pickFromGallery(mediaType);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
    );
  }

  Widget _buildSourceCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1A),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF4CAF50), width: 1),
        ),
        child: Column(
          children: [
            Icon(icon, color: const Color(0xFF4CAF50), size: 32),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(color: Colors.grey, fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickFromCamera(String mediaType) async {
    try {
      File? file;

      switch (mediaType) {
        case 'image':
          file = await UploadService.pickImageFromCamera();
          break;
        case 'video':
          file = await UploadService.pickVideoFromCamera();
          break;
        case 'audio':
          _showAudioRecordingDialog();
          return;
      }

      if (file != null) {
        _uploadFile(file, mediaType);
      }
    } catch (e) {
      CustomSnackBar.showError(context, 'Failed to capture $mediaType: $e');
    }
  }

  Future<void> _pickFromGallery(String mediaType) async {
    try {
      if (mediaType == 'audio') {
        final platformFile = await UploadService.pickAudioFromGallery();
        if (platformFile != null && platformFile.path != null) {
          final file = File(platformFile.path!);
          _uploadFile(file, mediaType);
        }
      } else {
        File? file;

        switch (mediaType) {
          case 'image':
            file = await UploadService.pickImageFromGallery();
            break;
          case 'video':
            file = await UploadService.pickVideoFromGallery();
            break;
        }

        if (file != null) {
          _uploadFile(file, mediaType);
        }
      }
    } catch (e) {
      CustomSnackBar.showError(context, 'Failed to pick $mediaType: $e');
    }
  }

  void _showAudioRecordingDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => BlocProvider(
            create:
                (context) => AudioRecordingBloc(
                  ServiceContainer().audioRecordingUseCases,
                )..add(AudioRecordingInitialize()),
            child: CleanAudioRecordingWidget(
              onRecordingSaved: (audioFile) {
                Navigator.of(context).pop(); // Close recording dialog
                _showAudioPreviewDialog(audioFile);
              },
              onCancel: () {
                Navigator.of(context).pop(); // Close recording dialog
              },
            ),
          ),
    );
  }

  void _showAudioPreviewDialog(File audioFile) {
    showDialog(
      context: context,
      builder:
          (context) => Dialog(
            backgroundColor: const Color(0xFF2A2A2A),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Container(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.audiotrack,
                    color: Color(0xFF4CAF50),
                    size: 48,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Audio Recorded',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'File: ${audioFile.path.split('/').last}',
                    style: const TextStyle(color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      TextButton(
                        onPressed: () {
                          Navigator.of(context).pop(); // Close preview dialog
                          // Delete the recorded file
                          audioFile.deleteSync();
                        },
                        child: const Text(
                          'Discard',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).pop(); // Close preview dialog
                          _uploadFile(audioFile, 'audio');
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4CAF50),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text(
                          'Upload',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
    );
  }

  void _uploadFile(File file, String mediaType) {
    final fileName = file.path.split('/').last;

    context.read<MediaBloc>().add(
      UploadMediaFile(file: file, fileName: fileName, fileType: mediaType),
    );
  }
}
