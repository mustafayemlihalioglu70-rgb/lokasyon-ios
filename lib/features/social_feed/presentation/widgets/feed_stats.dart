import 'package:flutter/material.dart';

class FeedStats extends StatelessWidget {
  final int likeCount;
  final int commentCount;
  final VoidCallback? onCommentStatsTap;

  const FeedStats({
    super.key,
    required this.likeCount,
    required this.commentCount,
    this.onCommentStatsTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 2.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$likeCount beğeni',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.0),
          ),
          if (commentCount > 0)
            GestureDetector(
              onTap: onCommentStatsTap,
              child: Padding(
                padding: const EdgeInsets.only(top: 4.0),
                child: Text(
                  '$commentCount yorumun tümünü gör',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 13.0,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
