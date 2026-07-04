import 'package:isar/isar.dart';

part 'pending_event_action.g.dart';

@collection
class PendingEventAction {
  Id id = Isar.autoIncrement;

  @Index()
  String? actionType; // 'create' | 'join' | 'leave' | 'cancel'

  String? eventId; // ID of the event being acted upon

  // Fields specific to creation action
  String? title;
  String? description;
  double? latitude;
  double? longitude;
  DateTime? startAt;
  DateTime? endAt;
  String? visibility;
  int? capacity;
  String? city;
  String? country;

  // Status and Queue properties
  String? status; // 'Pending' | 'Uploading' | 'Failed' | 'Completed'
  DateTime? createdAt;
  bool? isMockLocation;
}
