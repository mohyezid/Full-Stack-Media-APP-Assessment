import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/media_bloc.dart';
import '../widgets/media_grid_item.dart';
import '../widgets/media_filter_chips.dart';
import '../widgets/full_screen_photo_view.dart';
import '../widgets/video_player_widget.dart';
import '../widgets/audio_player_widget.dart';
import 'upload_page.dart';
import '../../../auth/presentation/pages/profile_page.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../../core/utils/url_helper.dart';
import '../../domain/entities/media_file.dart';

class MediaLibraryPage extends StatefulWidget {
  const MediaLibraryPage({super.key});

  @override
  State<MediaLibraryPage> createState() => _MediaLibraryPageState();
}

class _MediaLibraryPageState extends State<MediaLibraryPage> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'All';
  List<dynamic> _allMediaFiles =
      []; // Store all media files for client-side filtering
  List<dynamic> _filteredMediaFiles = []; // Store filtered results

  @override
  void initState() {
    super.initState();
    _loadAllMedia();
  }

  void _loadAllMedia() {
    // Load all media files without any filters for client-side filtering
    context.read<MediaBloc>().add(const LoadMediaFiles());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A1A),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.menu, color: Colors.white),
          onPressed: () {},
        ),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Media Library',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Your uploaded files',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
        actions: [
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfilePage()),
              );
            },
            child: BlocBuilder<AuthBloc, AuthState>(
              builder: (context, authState) {
                if (authState is AuthAuthenticated &&
                    authState.user.avatarUrl != null &&
                    authState.user.avatarUrl!.isNotEmpty) {
                  return CircleAvatar(
                    radius: 18,
                    backgroundColor: const Color(0xFF4CAF50),
                    backgroundImage: NetworkImage(
                      UrlHelper.getAvatarUrl(authState.user.avatarUrl),
                    ),
                  );
                }
                return CircleAvatar(
                  radius: 18,
                  backgroundColor: const Color(0xFF4CAF50),
                  child: const Icon(
                    Icons.person,
                    color: Colors.white,
                    size: 20,
                  ),
                );
              },
            ),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF2A2A2A),
                borderRadius: BorderRadius.circular(12),
              ),
              child: TextField(
                controller: _searchController,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: 'Search files...',
                  hintStyle: TextStyle(color: Colors.grey),
                  prefixIcon: Icon(Icons.search, color: Colors.grey),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(16),
                ),
                onChanged: (value) {
                  _performSearch(value);
                },
              ),
            ),
          ),

          // Filter Chips
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: MediaFilterChips(
              selectedFilter: _selectedFilter,
              onFilterChanged: (filter) {
                setState(() {
                  _selectedFilter = filter;
                });
                _performClientSideFiltering();
              },
            ),
          ),

          const SizedBox(height: 16),

          // Media Grid
          Expanded(
            child: BlocBuilder<MediaBloc, MediaState>(
              builder: (context, state) {
                if (state is MediaLoading && _allMediaFiles.isEmpty) {
                  return const Center(
                    child: CircularProgressIndicator(color: Color(0xFF4CAF50)),
                  );
                }

                if (state is MediaLoaded) {
                  // Store all media files for client-side filtering
                  if (_allMediaFiles.isEmpty ||
                      _allMediaFiles.length != state.mediaFiles.length) {
                    _allMediaFiles = List.from(state.mediaFiles);
                    _filteredMediaFiles = List.from(state.mediaFiles);
                    // Apply current filter after loading
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      _performClientSideFiltering();
                    });
                  }
                }

                // Use filtered results or all media files if no filtering applied
                final displayFiles =
                    _filteredMediaFiles.isNotEmpty || _allMediaFiles.isNotEmpty
                        ? _filteredMediaFiles
                        : (state is MediaLoaded
                            ? state.mediaFiles
                            : <dynamic>[]);

                if (state is MediaError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 64,
                          color: Colors.red,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Error loading media files',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          state.message,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            _allMediaFiles.clear();
                            _filteredMediaFiles.clear();
                            _loadAllMedia();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF4CAF50),
                          ),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }

                if (displayFiles.isEmpty && _allMediaFiles.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.photo_library_outlined,
                          size: 64,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'No media files yet',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                            color: Colors.grey,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Upload your first media file to get started',
                          style: TextStyle(fontSize: 14, color: Colors.grey),
                        ),
                      ],
                    ),
                  );
                }

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: GridView.builder(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.85,
                        ),
                    itemCount: displayFiles.length,
                    itemBuilder: (context, index) {
                      final mediaFile = displayFiles[index];
                      return MediaGridItem(
                        mediaFile: mediaFile,
                        onTap: () => _openMediaViewer(mediaFile, index),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const UploadPage()),
          );
          // Reload media when returning from upload page
          if (result == true || mounted) {
            _allMediaFiles.clear();
            _filteredMediaFiles.clear();
            _loadAllMedia();
          }
        },
        backgroundColor: const Color(0xFF4CAF50),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  void _performClientSideFiltering() {
    List<dynamic> filtered = List.from(_allMediaFiles);

    // Apply search filter
    final searchQuery = _searchController.text.toLowerCase().trim();
    if (searchQuery.isNotEmpty) {
      filtered =
          filtered.where((media) {
            final fileName = (media.fileName ?? '').toLowerCase();
            return fileName.contains(searchQuery);
          }).toList();
    }

    // Apply type filter
    if (_selectedFilter != 'All') {
      filtered =
          filtered.where((media) {
            // Handle both MediaType enum and string
            final MediaType mediaType =
                media.fileType is MediaType
                    ? media.fileType as MediaType
                    : _getMediaTypeFromString(media.fileType?.toString() ?? '');

            switch (_selectedFilter) {
              case 'Images':
                return mediaType == MediaType.image;
              case 'Videos':
                return mediaType == MediaType.video;
              case 'Audio':
                return mediaType == MediaType.audio;
              default:
                return true;
            }
          }).toList();
    }

    setState(() {
      _filteredMediaFiles = filtered;
    });
  }

  void _performSearch(String query) {
    _performClientSideFiltering();
  }

  void _openMediaViewer(dynamic mediaFile, int index) {
    // Convert dynamic to MediaFile if needed
    final MediaFile media =
        mediaFile is MediaFile
            ? mediaFile
            : MediaFile(
              id: mediaFile.id ?? '',
              userId: mediaFile.userId ?? '',
              fileName: mediaFile.fileName ?? '',
              fileUrl: mediaFile.fileUrl ?? '',
              fileType:
                  mediaFile.fileType is MediaType
                      ? mediaFile.fileType as MediaType
                      : _getMediaTypeFromString(
                        mediaFile.fileType?.toString() ?? '',
                      ),
              mimeType: mediaFile.mimeType ?? '',
              fileSize: mediaFile.fileSize ?? 0,
              isPublic: mediaFile.isPublic ?? true,
              createdAt: mediaFile.createdAt ?? DateTime.now(),
              updatedAt: mediaFile.updatedAt ?? DateTime.now(),
            );

    final String fileTypeString = media.fileType.toString().split('.').last;

    if (fileTypeString == 'image' || media.mimeType.contains('image')) {
      // Show image viewer
      final imageFiles =
          _filteredMediaFiles
              .where((file) {
                final type =
                    file.fileType is MediaType
                        ? file.fileType as MediaType
                        : _getMediaTypeFromString(
                          file.fileType?.toString() ?? '',
                        );
                return type == MediaType.image;
              })
              .map(
                (file) =>
                    file is MediaFile
                        ? file
                        : MediaFile(
                          id: file.id ?? '',
                          userId: file.userId ?? '',
                          fileName: file.fileName ?? '',
                          fileUrl: file.fileUrl ?? '',
                          fileType:
                              file.fileType is MediaType
                                  ? file.fileType as MediaType
                                  : _getMediaTypeFromString(
                                    file.fileType?.toString() ?? '',
                                  ),
                          mimeType: file.mimeType ?? '',
                          fileSize: file.fileSize ?? 0,
                          isPublic: file.isPublic ?? true,
                          createdAt: file.createdAt ?? DateTime.now(),
                          updatedAt: file.updatedAt ?? DateTime.now(),
                        ),
              )
              .toList();

      final imageIndex = imageFiles.indexWhere((file) => file.id == media.id);

      Navigator.push(
        context,
        MaterialPageRoute(
          builder:
              (context) => FullScreenPhotoView(
                mediaFiles: imageFiles,
                initialIndex: imageIndex >= 0 ? imageIndex : 0,
              ),
        ),
      );
    } else if (fileTypeString == 'video' || media.mimeType.contains('video')) {
      // Show video player
      Navigator.push(
        context,
        MaterialPageRoute(
          builder:
              (context) => Scaffold(
                backgroundColor: Colors.black,
                appBar: AppBar(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  title: Text(media.fileName),
                ),
                body: VideoPlayerWidget(mediaFile: media),
              ),
        ),
      );
    } else if (fileTypeString == 'audio' || media.mimeType.contains('audio')) {
      // Show audio player
      Navigator.push(
        context,
        MaterialPageRoute(
          builder:
              (context) => Scaffold(
                backgroundColor: const Color(0xFF1A1A1A),
                appBar: AppBar(
                  backgroundColor: const Color(0xFF1A1A1A),
                  foregroundColor: Colors.white,
                  title: Text(media.fileName),
                ),
                body: Center(child: AudioPlayerWidget(mediaFile: media)),
              ),
        ),
      );
    }
  }

  MediaType _getMediaTypeFromString(String fileType) {
    final type = fileType.toLowerCase();
    if (type.contains('image') ||
        type.contains('jpg') ||
        type.contains('jpeg') ||
        type.contains('png') ||
        type.contains('gif')) {
      return MediaType.image;
    } else if (type.contains('video') ||
        type.contains('mp4') ||
        type.contains('mov') ||
        type.contains('webm')) {
      return MediaType.video;
    } else if (type.contains('audio') ||
        type.contains('mp3') ||
        type.contains('wav') ||
        type.contains('m4a')) {
      return MediaType.audio;
    } else {
      return MediaType.image; // default fallback
    }
  }
}
