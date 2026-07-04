import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/social_post.dart';
import '../../../discover/domain/entities/discover_marker.dart' as dm;
import '../../../../core/utils/geohash_helper.dart';
import '../providers/social_feed_providers.dart';
import '../../../discover/presentation/providers/discover_providers.dart';
import '../../../../core/services/map_interaction_service.dart';
import 'package:visibility_detector/visibility_detector.dart';
import '../../../profile/presentation/providers/profile_prefetch_provider.dart';
import 'feed_header.dart';
import 'feed_carousel.dart';
import 'feed_actions.dart';
import 'feed_caption.dart';
import 'feed_stats.dart';
import 'comments_bottom_sheet.dart';

class FeedCard extends ConsumerWidget {
  final SocialPost post;

  const FeedCard({
    super.key,
    required this.post,
  });

  void _openCommentsBottomSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => CommentsBottomSheet(postId: post.postId),
    );
  }

  void _openOnMap(BuildContext context, WidgetRef ref) {
    // 1. Move map camera
    MapInteractionService.instance.animateTo(
      post.latitude,
      post.longitude,
      zoom: 16.0,
    );

    // 2. Set selected marker
    final selectedMarker = dm.DiscoverMarker(
      id: post.locationId,
      title: post.locationName,
      description: post.caption,
      latitude: post.latitude,
      longitude: post.longitude,
      type: dm.DiscoverMarkerType.business,
      geohash: GeohashHelper.encode(post.latitude, post.longitude),
    );
    ref.read(selectedMarkerNotifierProvider.notifier).select(selectedMarker);

    // 3. Switch to Discover tab branch (index 0)
    try {
      StatefulNavigationShell.of(context).goBranch(0);
    } catch (_) {
      try {
        context.go('/app/discover');
      } catch (e) {
        debugPrint('GoRouter navigation failed: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return VisibilityDetector(
      key: Key('feed_card_${post.postId}'),
      onVisibilityChanged: (info) {
        if (info.visibleFraction > 0.2) {
          ref.read(profilePrefetchProvider.notifier).prefetch(post.authorId);
        }
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFAEF),
          borderRadius: BorderRadius.circular(20.0),
          border: Border.all(color: AppPalette.borderSubtle, width: 1.0),
          boxShadow: const [
            BoxShadow(
              color: AppPalette.shadowColor,
              blurRadius: 12.0,
              spreadRadius: 0,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Header
              FeedHeader(
                authorName: post.authorName,
                authorAvatarUrl: post.authorAvatarUrl,
                locationName: post.locationName,
                createdAt: post.createdAt,
                isBusinessAuthor: post.isBusinessAuthor,
                onLocationTap: () => _openOnMap(context, ref),
                onAuthorTap: () {
                  ref.read(profilePrefetchProvider.notifier).prefetch(post.authorId);
                  context.push('/profile/${post.authorId}');
                },
              ),

              // 2. Carousel Media
              FeedCarousel(attachments: post.attachments),

              // 3. Actions Tray
              FeedActions(
                isLiked: post.isLiked,
                isSaved: post.isSaved,
                onLikeTap: () => ref.read(feedNotifierProvider.notifier).toggleLike(post.postId),
                onCommentTap: () => _openCommentsBottomSheet(context),
                onSaveTap: () => ref.read(feedNotifierProvider.notifier).toggleSave(post.postId),
                onShareTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Paylaşım bağlantısı kopyalandı!')),
                  );
                },
                onMapTap: () => _openOnMap(context, ref),
              ),

              // 4. Stats Summary
              FeedStats(
                likeCount: post.likeCount,
                commentCount: post.commentCount,
                onCommentStatsTap: () => _openCommentsBottomSheet(context),
              ),

              // 5. Caption & Expandable text
              FeedCaption(
                authorName: post.authorName,
                caption: post.caption,
              ),

              const SizedBox(height: 12.0),
            ],
          ),
        ),
      ),
    );
  }
}
