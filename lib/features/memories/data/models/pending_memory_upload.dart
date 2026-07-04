import 'package:isar/isar.dart';

part 'pending_memory_upload.g.dart';

@collection
class PendingMemoryUpload {
  Id id = Isar.autoIncrement;

  late String title;
  late String description;
  late double latitude;
  late double longitude;
  late String city;
  late String country;
  late List<String> localImagePaths;
  late String status; // 'Pending', 'Uploading', 'Failed', 'Completed'
  late bool isMockLocation;
  late DateTime createdAt;
}
