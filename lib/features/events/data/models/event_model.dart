import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/utils/geohash_helper.dart';
import '../../domain/entities/event.dart';

class EventModel {
  final String id;
  final String hostId;
  final String hostName;
  final String? hostAvatarUrl;
  final String title;
  final String description;
  final double latitude;
  final double longitude;
  final String city;
  final String country;
  final DateTime startAt;
  final DateTime endAt;
  final String visibility;
  final int capacity;
  final int participantCount;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isMockLocation;

  EventModel({
    required this.id,
    required this.hostId,
    required this.hostName,
    this.hostAvatarUrl,
    required this.title,
    required this.description,
    required this.latitude,
    required this.longitude,
    required this.city,
    required this.country,
    required this.startAt,
    required this.endAt,
    required this.visibility,
    required this.capacity,
    required this.participantCount,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.isMockLocation,
  });

  factory EventModel.fromJson(Map<String, dynamic> json) {
    return EventModel(
      id: json['eventId'] as String? ?? json['id'] as String? ?? '',
      hostId: json['hostId'] as String? ?? '',
      hostName: json['hostName'] as String? ?? 'Anonim',
      hostAvatarUrl: json['hostAvatarUrl'] as String?,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      city: json['city'] as String? ?? '',
      country: json['country'] as String? ?? '',
      startAt: json['startAt'] is Timestamp
          ? (json['startAt'] as Timestamp).toDate()
          : DateTime.tryParse(json['startAt']?.toString() ?? '') ?? DateTime.now(),
      endAt: json['endAt'] is Timestamp
          ? (json['endAt'] as Timestamp).toDate()
          : DateTime.tryParse(json['endAt']?.toString() ?? '') ?? DateTime.now(),
      visibility: json['visibility'] as String? ?? 'public',
      capacity: (json['capacity'] as num?)?.toInt() ?? 0,
      participantCount: (json['participantCount'] as num?)?.toInt() ?? 0,
      status: json['status'] as String? ?? 'active',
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
      'hostId': hostId,
      'hostName': hostName,
      'hostAvatarUrl': hostAvatarUrl,
      'title': title,
      'description': description,
      'latitude': latitude,
      'longitude': longitude,
      'city': city,
      'country': country,
      'startAt': startAt.toIso8601String(),
      'endAt': endAt.toIso8601String(),
      'visibility': visibility,
      'capacity': capacity,
      'participantCount': participantCount,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isMockLocation': isMockLocation,
      'geohash': GeohashHelper.encode(latitude, longitude, precision: 9),
    };
  }

  Map<String, dynamic> toFirestore() {
    return {
      'hostId': hostId,
      'hostName': hostName,
      'hostAvatarUrl': hostAvatarUrl,
      'title': title,
      'description': description,
      'latitude': latitude,
      'longitude': longitude,
      'city': city,
      'country': country,
      'startAt': Timestamp.fromDate(startAt),
      'endAt': Timestamp.fromDate(endAt),
      'visibility': visibility,
      'capacity': capacity,
      'participantCount': participantCount,
      'status': status,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'isMockLocation': isMockLocation,
      'geohash': GeohashHelper.encode(latitude, longitude, precision: 9),
    };
  }

  Event toEntity() {
    return Event(
      id: id,
      hostId: hostId,
      hostName: hostName,
      hostAvatarUrl: hostAvatarUrl,
      title: title,
      description: description,
      latitude: latitude,
      longitude: longitude,
      city: city,
      country: country,
      startAt: startAt,
      endAt: endAt,
      visibility: visibility,
      capacity: capacity,
      participantCount: participantCount,
      status: status,
      createdAt: createdAt,
      updatedAt: updatedAt,
      isMockLocation: isMockLocation,
    );
  }

  factory EventModel.fromEntity(Event entity) {
    return EventModel(
      id: entity.id,
      hostId: entity.hostId,
      hostName: entity.hostName,
      hostAvatarUrl: entity.hostAvatarUrl,
      title: entity.title,
      description: entity.description,
      latitude: entity.latitude,
      longitude: entity.longitude,
      city: entity.city,
      country: entity.country,
      startAt: entity.startAt,
      endAt: entity.endAt,
      visibility: entity.visibility,
      capacity: entity.capacity,
      participantCount: entity.participantCount,
      status: entity.status,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
      isMockLocation: entity.isMockLocation,
    );
  }
}
