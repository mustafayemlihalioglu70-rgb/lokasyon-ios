import 'package:flutter/material.dart';
import '../../../../core/widgets/safe_image.dart';
import '../../domain/entities/feed_attachment.dart';

class FeedCarousel extends StatefulWidget {
  final List<FeedAttachment> attachments;

  const FeedCarousel({
    super.key,
    required this.attachments,
  });

  @override
  State<FeedCarousel> createState() => _FeedCarouselState();
}

class _FeedCarouselState extends State<FeedCarousel> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    if (widget.attachments.isEmpty) return const SizedBox.shrink();

    return AspectRatio(
      aspectRatio: 1.0,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          PageView.builder(
            itemCount: widget.attachments.length,
            onPageChanged: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            itemBuilder: (context, index) {
              final media = widget.attachments[index];
              return SafeImage(
                imageUrl: media.url,
                fit: BoxFit.cover,
              );
            },
          ),
          
          if (widget.attachments.length > 1)
            Positioned(
              bottom: 12.0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  widget.attachments.length,
                  (index) => Container(
                    margin: const EdgeInsets.symmetric(horizontal: 3.0),
                    width: _currentIndex == index ? 8.0 : 6.0,
                    height: _currentIndex == index ? 8.0 : 6.0,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _currentIndex == index
                          ? Colors.white
                          : Colors.white.withValues(alpha: 0.5),
                    ),
                  ),
                ),
              ),
            ),
            
          if (widget.attachments.length > 1)
            Positioned(
              top: 12.0,
              right: 12.0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(12.0),
                ),
                child: Text(
                  '${_currentIndex + 1}/${widget.attachments.length}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12.0,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
