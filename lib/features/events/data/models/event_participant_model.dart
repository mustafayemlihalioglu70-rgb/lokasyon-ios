import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/event_participant.dart';

class EventParticipantModel {
  final String userId;
  final String userName;
  final String? userAvatarUrl;
  final DateTime joinedAt;

  EventParticipantModel({
    required this.userId,
    required this.userName,
    this.userAvatarUrl,
    required this.joinedAt,
  });

  factory EventParticipantModel.fromJson(Map<String, dynamic> json) {
    return EventParticipantModel(
      userId: json['userId'] as String? ?? json['id'] as String? ?? '',
      userName: json['userName'] as String? ?? 'Anonim',
      userAvatarUrl: json['userAvatarUrl'] as String?,
      joinedAt: json['joinedAt'] is Timestamp
          ? (json['joinedAt'] as Timestamp).toDate()
          : DateTime.tryParse(json['joinedAt']?.toString() ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'userName': userName,
      'userAvatarUrl': userAvatarUrl,
      'joinedAt': joinedAt.toIso8601String(),
    };
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'userName': userName,
      'userAvatarUrl': userAvatarUrl,
      'joinedAt': FieldValue.serverTimestamp(),
    };
  }

  EventParticipant toEntity() {
    return EventParticipant(
      userId: userId,
      userName: userName,
      userAvatarUrl: userAvatarUrl,
      joinedAt: joinedAt,
    );
  }

  factory EventParticipantModel.fromEntity(EventParticipant entity) {
    return EventParticipantModel(
      userId: entity.userId,
      userName: entity.userName,
      userAvatarUrl: entity.userAvatarUrl,
      joinedAt: entity.joinedAt,
    );
  }
}
