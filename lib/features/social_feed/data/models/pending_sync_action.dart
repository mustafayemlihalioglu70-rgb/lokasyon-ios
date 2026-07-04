import 'package:isar/isar.dart';

part 'pending_sync_action.g.dart';

@collection
class PendingSyncAction {
  Id id = Isar.autoIncrement;

  late String actionType; // 'like', 'comment', 'save'
  late String postId;
  late String payload; // JSON payload: e.g. {"isLiked": true} or {"content": "text", "parentId": "id"}
  late DateTime createdAt;
}
