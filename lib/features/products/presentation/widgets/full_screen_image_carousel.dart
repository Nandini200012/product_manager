import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import 'gallery_thumbnail_strip.dart';

class FullScreenImageCarousel extends StatefulWidget {
  const FullScreenImageCarousel({
    super.key,
    required this.images,
    this.initialIndex = 0,
  });

  final List<String> images;
  final int initialIndex;

  @override
  State<FullScreenImageCarousel> createState() =>
      _FullScreenImageCarouselState();
}

class _FullScreenImageCarouselState extends State<FullScreenImageCarousel> {
  late final PageController _controller;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, widget.images.length - 1);
    _controller = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.imageSurface,
      appBar: AppBar(
        backgroundColor: AppTheme.imageSurface,
        foregroundColor: AppTheme.inkPrimary,
        leading: IconButton(
          tooltip: 'Close',
          onPressed: () => Navigator.of(context).pop(_currentIndex),
          icon: const Icon(Icons.close_rounded),
        ),
        centerTitle: true,
        title: Text(
          '${_currentIndex + 1} / ${widget.images.length}',
          style: const TextStyle(
            color: AppTheme.inkPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _controller,
              itemCount: widget.images.length,
              onPageChanged: (index) => setState(() => _currentIndex = index),
              itemBuilder: (context, index) {
                return InteractiveViewer(
                  minScale: 1.0,
                  maxScale: 4.0,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Image.network(
                        widget.images[index],
                        fit: BoxFit.contain,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(
                              Icons.broken_image_outlined,
                              size: 56,
                              color: Color(0xFF94A3B8),
                            ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          if (widget.images.length > 1)
            SafeArea(
              top: false,
              child: GalleryThumbnailStrip(
                images: widget.images,
                currentIndex: _currentIndex,
                height: 76,
                itemWidth: 56,
                itemBackground: Colors.white,
                onTap: (index) => _controller.animateToPage(
                  index,
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOut,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
