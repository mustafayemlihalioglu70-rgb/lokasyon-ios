import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/memory.dart';
import '../../../../core/utils/geohash_helper.dart';

class MemoryModel {
  final String id;
  final String ownerId;
  final String ownerName;
  final String? ownerAvatarUrl;
  final String title;
  final String description;
  final double latitude;
  final double longitude;
  final String city;
  final String country;
  final List<String> imageUrls;
  final String? thumbnailUrl;
  final int likeCount;
  final int commentCount;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isMockLocation;

  MemoryModel({
    required this.id,
    required this.ownerId,
    required this.ownerName,
    this.ownerAvatarUrl,
    required this.title,
    required this.description,
    required this.latitude,
    required this.longitude,
    required this.city,
    required this.country,
    required this.imageUrls,
    this.thumbnailUrl,
    required this.likeCount,
    required this.commentCount,
    required this.createdAt,
    required this.updatedAt,
    required this.isMockLocation,
  });

  factory MemoryModel.fromJson(Map<String, dynamic> json) {
    return MemoryModel(
      id: json['memoryId'] as String? ?? json['id'] as String? ?? '',
      ownerId: json['ownerId'] as String? ?? '',
      ownerName: json['ownerName'] as String? ?? 'Anonim',
      ownerAvatarUrl: json['ownerAvatarUrl'] as String?,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      city: json['city'] as String? ?? '',
      country: json['country'] as String? ?? '',
      imageUrls: List<String>.from((json['imageUrls'] ?? <dynamic>[]) as Iterable),
      thumbnailUrl: json['thumbnailUrl'] as String?,
      likeCount: (json['likeCount'] as num?)?.toInt() ?? 0,
      commentCount: (json['commentCount'] as num?)?.toInt() ?? 0,
      createdAt: json['createdAt'] is Timestamp
          ? (json['createdAt'] as Timestamp).toDate()
          : DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? DateTime.now(),
      updatedAt: json['updatedAt'] is Timestamp
          ? (json['updatedAt'] as Timestamp).toDate()
          : DateTime.tryParse(json['updatedAt']?.toString() ?? '') ?? DateTime.now(),
      isMockLocation: json['isMockLocation'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ownerId': ownerId,
      'ownerName': ownerName,
      'ownerAvatarUrl': ownerAvatarUrl,
      'title': title,
      'description': description,
      'latitude': latitude,
      'longitude': longitude,
      'city': city,
      'country': country,
      'imageUrls': imageUrls,
      'thumbnailUrl': thumbnailUrl,
      'likeCount': likeCount,
      'commentCount': commentCount,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isMockLocation': isMockLocation,
      'geohash': GeohashHelper.encode(latitude, longitude, precision: 9),
    };
  }

  Map<String, dynamic> toFirestore() {
    return {
      'ownerId': ownerId,
      'ownerName': ownerName,
      'ownerAvatarUrl': ownerAvatarUrl,
      'title': title,
      'description': description,
      'latitude': latitude,
      'longitude': longitude,
      'city': city,
      'country': country,
      'imageUrls': imageUrls,
      'thumbnailUrl': thumbnailUrl,
      'likeCount': likeCount,
      'commentCount': commentCount,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'isMockLocation': isMockLocation,
      'geohash': GeohashHelper.encode(latitude, longitude, precision: 9),
    };
  }

  Memory toEntity() {
    return Memory(
      id: id,
      ownerId: ownerId,
      ownerName: ownerName,
      ownerAvatarUrl: ownerAvatarUrl,
      title: title,
      description: description,
      latitude: latitude,
      longitude: longitude,
      city: city,
      country: country,
      imageUrls: imageUrls,
      thumbnailUrl: thumbnailUrl,
      likeCount: likeCount,
      commentCount: commentCount,
      createdAt: createdAt,
      updatedAt: updatedAt,
      isMockLocation: isMockLocation,
    );
  }

  factory MemoryModel.fromEntity(Memory entity) {
    return MemoryModel(
      id: entity.id,
      ownerId: entity.ownerId,
      ownerName: entity.ownerName,
      ownerAvatarUrl: entity.ownerAvatarUrl,
      title: entity.title,
      description: entity.description,
      latitude: entity.latitude,
      longitude: entity.longitude,
      city: entity.city,
      country: entity.country,
      imageUrls: entity.imageUrls,
      thumbnailUrl: entity.thumbnailUrl,
      likeCount: entity.likeCount,
      commentCount: entity.commentCount,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
      isMockLocation: entity.isMockLocation,
    );
  }
}
