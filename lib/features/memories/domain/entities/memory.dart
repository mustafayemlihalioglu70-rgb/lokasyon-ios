import 'package:freezed_annotation/freezed_annotation.dart';

part 'memory.freezed.dart';

@freezed
class Memory with _$Memory {
  const factory Memory({
    required String id,
    required String ownerId,
    required String ownerName,
    String? ownerAvatarUrl,
    required String title,
    required String description,
    required double latitude,
    required double longitude,
    required String city,
    required String country,
    required List<String> imageUrls,
    String? thumbnailUrl,
    required int likeCount,
    required int commentCount,
    required DateTime createdAt,
    required DateTime updatedAt,
    @Default(false) bool isMockLocation,
  }) = _Memory;
}
