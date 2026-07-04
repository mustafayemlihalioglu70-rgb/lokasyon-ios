import 'dart:math';
import '../entities/social_post.dart';

class FeedRanker {
  /// Sorts posts based on a computed score considering:
  /// - Interactions: likes and comments count.
  /// - Recency: Time decay penalty.
  /// - Proximity: Distance factor from current user position.
  /// - User Relations: Friend/Followed boost.
  static List<SocialPost> rank({
    required List<SocialPost> posts,
    double? currentLat,
    double? currentLng,
    Set<String> followedAuthorIds = const {},
  }) {
    final ranked = List<SocialPost>.from(posts);
    
    ranked.sort((a, b) {
      final scoreA = calculateScore(a, currentLat, currentLng, followedAuthorIds);
      final scoreB = calculateScore(b, currentLat, currentLng, followedAuthorIds);
      return scoreB.compareTo(scoreA); // High score first
    });

    return ranked;
  }

  static double calculateScore(
    SocialPost post,
    double? currentLat,
    double? currentLng,
    Set<String> followedAuthorIds,
  ) {
    // 1. Interactions Score (Likes weight = 2.0, Comments weight = 5.0)
    final double interactions = (post.likeCount * 2.0) + (post.commentCount * 5.0);

    // 2. Time Decay (Gravity formula)
    final hoursSinceCreated = DateTime.now().difference(post.createdAt).inMinutes / 60.0;
    // Prevent zero division, add time decay with gravity coefficient of 1.5
    final double timeDecay = pow(hoursSinceCreated + 2.0, 1.5).toDouble();

    // 3. Proximity Boost (if coordinates available)
    double proximityBoost = 1.0;
    if (currentLat != null && currentLng != null) {
      final distanceKm = _calculateDistance(
        currentLat,
        currentLng,
        post.latitude,
        post.longitude,
      );
      // Close posts (within 5km) get higher boost. Boost decays as distance increases.
      proximityBoost = 1.0 + (10.0 / (distanceKm + 1.0));
    }

    // 4. Relationship Boost
    final double relationshipBoost = followedAuthorIds.contains(post.authorId) ? 2.5 : 1.0;

    // Final combined score formula
    return ((interactions + 1.0) / timeDecay) * proximityBoost * relationshipBoost;
  }

  static double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    const r = 6371.0; // Earth radius in km
    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRadians(lat1)) * cos(_toRadians(lat2)) * sin(dLon / 2) * sin(dLon / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return r * c;
  }

  static double _toRadians(double degree) {
    return degree * pi / 180.0;
  }
}
