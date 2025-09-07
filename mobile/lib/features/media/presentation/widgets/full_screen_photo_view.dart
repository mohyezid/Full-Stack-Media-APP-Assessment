// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/theme_constants.dart';
import '../../domain/entities/media_file.dart';

class FullScreenPhotoView extends StatefulWidget {
  final List<MediaFile> mediaFiles;
  final int initialIndex;

  const FullScreenPhotoView({
    super.key,
    required this.mediaFiles,
    required this.initialIndex,
  });

  @override
  State<FullScreenPhotoView> createState() => _FullScreenPhotoViewState();
}

class _FullScreenPhotoViewState extends State<FullScreenPhotoView> {
  late PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  String _getImageUrl(MediaFile mediaFile) {
    if (mediaFile.fileUrl.isNotEmpty) {
      return mediaFile.fileUrl;
    } else {
      // Construct URL from base URL and file name
      return '${AppConstants.mediaBaseUrl}/media/${mediaFile.fileName}';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black.withOpacity(0.8),
        foregroundColor: Colors.white,
        title: Text(
          '${_currentIndex + 1} of ${widget.mediaFiles.length}',
          style: ThemeConstants.bodyMedium.copyWith(color: Colors.white),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
      body: PhotoViewGallery.builder(
        scrollPhysics: const BouncingScrollPhysics(),
        builder: (BuildContext context, int index) {
          final mediaFile = widget.mediaFiles[index];
          final imageUrl = _getImageUrl(mediaFile);

          return PhotoViewGalleryPageOptions(
            imageProvider: CachedNetworkImageProvider(imageUrl),
            initialScale: PhotoViewComputedScale.contained,
            minScale: PhotoViewComputedScale.contained * 0.8,
            maxScale: PhotoViewComputedScale.covered * 2,
            heroAttributes: PhotoViewHeroAttributes(tag: mediaFile.id),
            basePosition: Alignment(0.5, -0.15),
            errorBuilder: (context, error, stackTrace) {
              return Container(
                color: Colors.grey[300],
                child: const Center(
                  child: Icon(
                    Icons.error_outline,
                    size: 50,
                    color: Colors.grey,
                  ),
                ),
              );
            },
          );
        },
        itemCount: widget.mediaFiles.length,
        loadingBuilder: (context, event) {
          return Container(
            color: Colors.black,
            child: const Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),
          );
        },
        pageController: _pageController,
        onPageChanged: _onPageChanged,
      ),
    );
  }
}
