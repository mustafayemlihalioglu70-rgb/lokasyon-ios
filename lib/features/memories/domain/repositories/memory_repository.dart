import '../../../../core/utils/result.dart';
import '../../../../core/errors/failures.dart';
import '../entities/memory.dart';
import '../entities/memory_comment.dart';
import '../entities/memory_report_reason.dart';

abstract class MemoryRepository {
  Future<Result<Memory, Failure>> createMemory({
    required String title,
    required String description,
    required List<String> localImagePaths,
    required double latitude,
    required double longitude,
    required String city,
    required String country,
  });

  Future<Result<void, Failure>> deleteMemory(String memoryId);

  Future<Result<Memory, Failure>> getMemory(String memoryId);

  Future<Result<void, Failure>> toggleLike({
    required String memoryId,
    required bool isLiked,
  });

  Future<Result<MemoryComment, Failure>> addComment({
    required String memoryId,
    required String content,
    String? parentId,
  });

  Future<Result<List<MemoryComment>, Failure>> getComments(String memoryId);

  Future<Result<void, Failure>> reportMemory({
    required String memoryId,
    required MemoryReportReason reason,
    String? details,
  });

  Future<Result<void, Failure>> syncOfflineQueue();
}
