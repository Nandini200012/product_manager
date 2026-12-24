import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import 'full_screen_image_carousel.dart';
import 'gallery_overlays.dart';
import 'gallery_thumbnail_strip.dart';

export 'full_screen_image_carousel.dart';

class ProductImageGallery extends StatefulWidget {
  const ProductImageGallery({
    super.key,
    required this.productId,
    required this.images,
  });

  final int productId;
  final List<String> images;

  @override
  State<ProductImageGallery> createState() => _ProductImageGalleryState();
}

class _ProductImageGalleryState extends State<ProductImageGallery> {
  late final PageController _pageController;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _openFullScreen(int initialIndex) async {
    final selectedIndex = await Navigator.of(context).push<int>(
      MaterialPageRoute<int>(
        fullscreenDialog: true,
        builder: (_) => FullScreenImageCarousel(
          images: widget.images,
          initialIndex: initialIndex,
        ),
      ),
    );

    if (selectedIndex != null &&
        selectedIndex != _currentIndex &&
        _pageController.hasClients) {
      _pageController.jumpToPage(selectedIndex);
      setState(() => _currentIndex = selectedIndex);
    }
  }

  @override
  Widget build(BuildContext context) {
    final images = widget.images;
    final galleryHeight = (MediaQuery.sizeOf(context).height * 0.36).clamp(
      210.0,
      320.0,
    );

    if (images.isEmpty) {
      return Container(
        height: galleryHeight,
        color: AppTheme.imageSurface,
        child: const Center(
          child: Icon(Icons.image_not_supported_outlined, size: 56),
        ),
      );
    }

    return Column(
      children: [
        SizedBox(
          height: galleryHeight,
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              PageView.builder(
                controller: _pageController,
                itemCount: images.length,
                onPageChanged: (index) => setState(() => _currentIndex = index),
                itemBuilder: (context, index) =>
                    _buildPage(images[index], index),
              ),
              const GalleryFullscreenHint(),
              if (images.length > 1)
                GalleryDots(count: images.length, currentIndex: _currentIndex),
            ],
          ),
        ),
        if (images.length > 1)
          GalleryThumbnailStrip(
            images: images,
            currentIndex: _currentIndex,
            onTap: (index) => _pageController.animateToPage(
              index,
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
            ),
          ),
      ],
    );
  }

  Widget _buildPage(String url, int index) {
    final imageWidget = GestureDetector(
      onTap: () => _openFullScreen(index),
      child: Container(
        color: AppTheme.imageSurface,
        padding: const EdgeInsets.all(16),
        child: Image.network(
          url,
          fit: BoxFit.contain,
          loadingBuilder: (context, child, loadingProgress) =>
              loadingProgress == null
              ? child
              : const Center(child: CircularProgressIndicator()),
          errorBuilder: (context, error, stackTrace) => const Center(
            child: Icon(
              Icons.broken_image_outlined,
              size: 48,
              color: Color(0xFF94A3B8),
            ),
          ),
        ),
      ),
    );
    return index == 0
        ? Hero(tag: 'product-image-${widget.productId}', child: imageWidget)
        : imageWidget;
  }
}
