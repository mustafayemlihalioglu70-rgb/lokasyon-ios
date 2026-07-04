import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class FeedHeader extends StatelessWidget {
  final String authorName;
  final String? authorAvatarUrl;
  final String locationName;
  final DateTime createdAt;
  final bool isBusinessAuthor;
  final VoidCallback? onLocationTap;
  final VoidCallback? onAuthorTap;

  const FeedHeader({
    super.key,
    required this.authorName,
    this.authorAvatarUrl,
    required this.locationName,
    required this.createdAt,
    this.isBusinessAuthor = false,
    this.onLocationTap,
    this.onAuthorTap,
  });

  String _timeAgo(DateTime dateTime) {
    final difference = DateTime.now().difference(dateTime);
    if (difference.inMinutes < 1) return 'Az önce';
    if (difference.inMinutes < 60) return '${difference.inMinutes} dk önce';
    if (difference.inHours < 24) return '${difference.inHours} sa önce';
    return '${difference.inDays} d önce';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12.0),
      child: Row(
        children: [
          GestureDetector(
            onTap: onAuthorTap,
            child: Container(
              padding: const EdgeInsets.all(1.5),
              decoration: BoxDecoration(
                color: isBusinessAuthor ? const Color(0xFF0288D1) : AppPalette.primary,
                shape: BoxShape.circle,
              ),
              child: CircleAvatar(
                radius: 20,
                backgroundColor: AppPalette.background,
                backgroundImage: authorAvatarUrl != null ? NetworkImage(authorAvatarUrl!) : null,
                child: authorAvatarUrl == null ? const Icon(Icons.person_rounded, color: AppPalette.darkAccent, size: 20) : null,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: GestureDetector(
                        onTap: onAuthorTap,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                authorName,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontWeight: isBusinessAuthor ? FontWeight.w900 : FontWeight.w700,
                                  fontSize: isBusinessAuthor ? 15.0 : 14.5,
                                  color: AppPalette.primaryText,
                                  letterSpacing: isBusinessAuthor ? -0.1 : -0.2,
                                ),
                              ),
                            ),
                            if (isBusinessAuthor) ...[
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.verified_rounded,
                                color: Color(0xFF1DA1F2),
                                size: 16.0,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '• ${_timeAgo(createdAt)}',
                      style: const TextStyle(
                        color: AppPalette.secondaryText,
                        fontSize: 12.0,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                GestureDetector(
                  onTap: onLocationTap,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.location_on_rounded, size: 13.0, color: AppPalette.primary),
                      const SizedBox(width: 3),
                      Flexible(
                        child: Text(
                          locationName,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppPalette.primary,
                            fontWeight: FontWeight.w600,
                            fontSize: 12.0,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.more_horiz_rounded, color: AppPalette.secondaryText),
            onPressed: () {},
          ),
        ],
      ),
    );
  }
}
