import 'package:flutter_riverpod/flutter_riverpod.dart';

class BusinessReview {
  final String id;
  final String authorName;
  final String? authorAvatarUrl;
  final double rating;
  final String dateText;
  final String comment;
  final List<String> photos;
  final String? businessReply;
  final DateTime? repliedAt;

  const BusinessReview({
    required this.id,
    required this.authorName,
    this.authorAvatarUrl,
    required this.rating,
    required this.dateText,
    required this.comment,
    this.photos = const [],
    this.businessReply,
    this.repliedAt,
  });

  BusinessReview copyWith({
    String? businessReply,
    DateTime? repliedAt,
  }) {
    return BusinessReview(
      id: id,
      authorName: authorName,
      authorAvatarUrl: authorAvatarUrl,
      rating: rating,
      dateText: dateText,
      comment: comment,
      photos: photos,
      businessReply: businessReply ?? this.businessReply,
      repliedAt: repliedAt ?? this.repliedAt,
    );
  }
}

// 1. Business Membership Subscription Notifier
class BusinessSubscriptionNotifier extends StateNotifier<bool> {
  BusinessSubscriptionNotifier() : super(false); // Default: not subscribed

  void toggleSubscription() {
    state = !state;
  }

  void subscribe() {
    state = true;
  }

  void cancelSubscription() {
    state = false;
  }
}

final businessSubscriptionNotifierProvider =
    StateNotifierProvider<BusinessSubscriptionNotifier, bool>((ref) {
  return BusinessSubscriptionNotifier();
});

// 2. Business Reviews Notifier
class BusinessReviewsNotifier extends StateNotifier<List<BusinessReview>> {
  BusinessReviewsNotifier() : super(_initialMockReviews);

  static final List<BusinessReview> _initialMockReviews = [
    const BusinessReview(
      id: 'rev_1',
      authorName: 'Zeynep Kaya',
      authorAvatarUrl: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?auto=format&fit=crop&w=200&q=80',
      rating: 5.0,
      dateText: '2 saat önce',
      comment: 'Kahveler inanılmaz taze ve lezzetliydi! Özellikle Flat White tavsiye ederim. Atmosfer ve müzikler tam çalışmalık.',
      photos: [
        'https://images.unsplash.com/photo-1501339847302-ac426a4a7cbb?auto=format&fit=crop&w=400&q=80',
      ],
      businessReply: 'Güzel yorumunuz için çok teşekkür ederiz Zeynep Hanım! Sizi tekrar ağırlamaktan mutluluk duyarız. ☕',
    ),
    const BusinessReview(
      id: 'rev_2',
      authorName: 'Mehmet Demir',
      authorAvatarUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=200&q=80',
      rating: 4.5,
      dateText: 'Dün',
      comment: 'Hafta sonu arkadaşlarımla geldik, mekanın bahçe tasarımı harika. Servis biraz yoğundu ama personeller güler yüzlüydü.',
    ),
    const BusinessReview(
      id: 'rev_3',
      authorName: 'Elif Ay',
      authorAvatarUrl: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=200&q=80',
      rating: 5.0,
      dateText: '3 gün önce',
      comment: 'Kendi kavurdukları çekirdeklerden satın aldım. Evde V60 ile demledim, aroması muazzam. Kadıköy’ün en iyi roastery kafesi.',
      photos: [
        'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?auto=format&fit=crop&w=400&q=80',
      ],
    ),
    const BusinessReview(
      id: 'rev_4',
      authorName: 'Caner Öztürk',
      authorAvatarUrl: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=200&q=80',
      rating: 4.0,
      dateText: '1 hafta önce',
      comment: 'Tatlılar ve San Sebastian cheesecake harika. Akşam saatlerinde biraz gürültülü olabiliyor ama kahveler kalite.',
      businessReply: 'Geri bildiriminiz için teşekkürler Caner Bey! Akşam yoğunluğunda akustik düzenlemelerimiz devam ediyor.',
    ),
  ];

  void addReply(String reviewId, String replyText) {
    state = state.map((review) {
      if (review.id == reviewId) {
        return review.copyWith(
          businessReply: replyText,
          repliedAt: DateTime.now(),
        );
      }
      return review;
    }).toList();
  }
}

final businessReviewsNotifierProvider =
    StateNotifierProvider<BusinessReviewsNotifier, List<BusinessReview>>((ref) {
  return BusinessReviewsNotifier();
});
