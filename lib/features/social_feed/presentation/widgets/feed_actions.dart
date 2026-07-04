import 'package:flutter/material.dart';

class FeedActions extends StatelessWidget {
  final bool isLiked;
  final bool isSaved;
  final VoidCallback onLikeTap;
  final VoidCallback onCommentTap;
  final VoidCallback onSaveTap;
  final VoidCallback onShareTap;
  final VoidCallback onMapTap;

  const FeedActions({
    super.key,
    required this.isLiked,
    required this.isSaved,
    required this.onLikeTap,
    required this.onCommentTap,
    required this.onSaveTap,
    required this.onShareTap,
    required this.onMapTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 4.0),
      child: Row(
        children: [
          IconButton(
            icon: Icon(
              isLiked ? Icons.favorite : Icons.favorite_border,
              color: isLiked ? Colors.red : Colors.black,
            ),
            onPressed: onLikeTap,
          ),
          IconButton(
            icon: const Icon(Icons.mode_comment_outlined),
            onPressed: onCommentTap,
          ),
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: onShareTap,
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.pin_drop_outlined, color: Colors.deepPurple),
            tooltip: 'Haritada Göster',
            onPressed: onMapTap,
          ),
          IconButton(
            icon: Icon(
              isSaved ? Icons.bookmark : Icons.bookmark_border,
              color: isSaved ? Colors.deepPurple : Colors.black,
            ),
            onPressed: onSaveTap,
          ),
        ],
      ),
    );
  }
}
