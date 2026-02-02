import 'package:flutter/material.dart';
import 'package:personal_profile/theme/app_theme.dart';
import 'package:cross_file/cross_file.dart';
import 'package:cross_file_image/cross_file_image.dart';

class ThreeDCarousel extends StatefulWidget {
  final List<XFile> images;
  final VoidCallback onAddImage;
  final Color? themeColor;

  const ThreeDCarousel({
    super.key,
    required this.images,
    required this.onAddImage,
    this.themeColor,
  });

  @override
  State<ThreeDCarousel> createState() => _ThreeDCarouselState();
}

class _ThreeDCarouselState extends State<ThreeDCarousel> {
  late PageController _pageController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    // Use a slightly smaller fraction to keep items closer visually as they get smaller
    _pageController = PageController(viewportFraction: 0.45, initialPage: 0);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // If no images, show the add placeholder
    if (widget.images.isEmpty) {
      return _buildPlaceholder();
    }

    return Stack(
      alignment: Alignment.center,
      children: [
        PageView.builder(
          controller: _pageController,
          itemCount: widget.images.length + 1, // +1 for the "Add" card at the end
          onPageChanged: (int page) {
            setState(() {
              _currentPage = page;
            });
          },
          itemBuilder: (context, index) {
            return AnimatedBuilder(
              animation: _pageController,
              builder: (context, child) {
                double value = 0.0;
                if (_pageController.position.haveDimensions) {
                  value = index.toDouble() - _pageController.page!;
                } else {
                  value = (index - _currentPage).toDouble();
                }
                
                // 3D Perspective Transform
                final double rotateProps = value.clamp(-1.0, 1.0);
                
                // Significant scaling down for side items to enhance depth
                // abs=1 (neighbor) -> scale=0.6
                final double scale = 1.0 - (value.abs() * 0.4).clamp(0.0, 0.6); 
                
                final double opacity = 1.0 - (value.abs() * 0.5).clamp(0.0, 0.7);
                
                // Stronger rotation (0.9 rad ≈ 50 degrees) for more "pop"
                final double angle = -rotateProps * 0.9;

                final Matrix4 transform = Matrix4.identity()
                  ..setEntry(3, 2, 0.003) // Stronger perspective effect (near objects larger, far objects smaller)
                  ..rotateY(angle)
                  ..scale(scale, scale, scale);

                return Center(
                  child: Transform(
                    transform: transform,
                    alignment: Alignment.center,
                    child: Opacity(
                      opacity: opacity,
                      child: Container(
                        // Remove horizontal margin to allow closer overlap visualizing
                        margin: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.3),
                              blurRadius: 15,
                              offset: const Offset(0, 8),
                            )
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: AspectRatio(
                            aspectRatio: 3 / 4,
                            child: index == widget.images.length 
                                ? _buildAddButton()
                                : _buildImageCard(index, widget.images[index]),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildPlaceholder() {
    return Center(
      child: GestureDetector(
        onTap: widget.onAddImage,
        child: Container(
          width: 300,
          height: 400,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.woodBrown.withValues(alpha: 0.5), width: 2),
            boxShadow: [
              BoxShadow(
                color: AppTheme.inkBlack.withValues(alpha: 0.1),
                blurRadius: 10,
                offset: const Offset(4, 4),
              )
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add_photo_alternate_outlined, size: 60, color: AppTheme.woodBrown),
              const SizedBox(height: 16),
              Text(
                "添加雅集",
                style: TextStyle(
                  fontSize: 20,
                  color: AppTheme.woodBrown,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "点击选择多张照片制作相册",
                style: TextStyle(
                  fontSize: 14,
                  color: AppTheme.woodBrown.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImageCard(int index, XFile image) {
    return Container(
      color: AppTheme.ricePaper,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image(
            image: XFileImage(image),
            fit: BoxFit.cover,
          ),
          Positioned(
             top: 10,
             left: 10,
             child: Container(
               padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
               decoration: BoxDecoration(
                 color: Colors.black.withValues(alpha: 0.5),
                 borderRadius: BorderRadius.circular(12),
               ),
               child: Text(
                 "No.${index + 1}",
                 style: const TextStyle(color: Colors.white, fontSize: 12),
               ),
             ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddButton() {
    final color = widget.themeColor ?? AppTheme.cinnabar;
    return GestureDetector(
      onTap: widget.onAddImage,
      child: Container(
        color: AppTheme.ricePaper,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: color, width: 2),
              ),
              child: Icon(Icons.add, color: color, size: 30),
            ),
            const SizedBox(height: 16),
            Text("续写篇章", style: TextStyle(color: color)),
          ],
        ),
      ),
    );
  }
}
