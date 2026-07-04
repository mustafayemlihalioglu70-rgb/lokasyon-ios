import 'dart:async';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/memory.dart';
import '../../domain/entities/memory_comment.dart';
import '../../domain/repositories/memory_repository.dart';
import '../../data/datasources/memory_remote_data_source.dart';
import '../../data/datasources/memory_local_data_source.dart';
import '../../data/datasources/memory_image_processor.dart';
import '../../data/repositories_impl/memory_repository_impl.dart';
import '../../../discover/presentation/providers/discover_providers.dart';

part 'memory_providers.g.dart';

@riverpod
MemoryRepository memoryRepository(MemoryRepositoryRef ref) {
  return MemoryRepositoryImpl(
    remoteDataSource: MemoryRemoteDataSourceImpl(),
    localDataSource: MemoryLocalDataSourceImpl(),
    imageProcessor: const ClientMemoryImageProcessor(),
  );
}

@riverpod
class MemoryDetailNotifier extends _$MemoryDetailNotifier {
  late final MemoryRepository _repository;

  @override
  FutureOr<Memory> build(String memoryId) async {
    _repository = ref.watch(memoryRepositoryProvider);
    final result = await _repository.getMemory(memoryId);
    return result.fold(
      onSuccess: (memory) => memory,
      onFailure: (fail) => throw Exception(fail.message),
    );
  }

  Future<void> toggleLike(bool isLiked) async {
    final currentMemory = state.value;
    if (currentMemory == null) return;

    // Optimistic state update
    state = AsyncData(currentMemory.copyWith(
      likeCount: isLiked ? currentMemory.likeCount + 1 : currentMemory.likeCount - 1,
    ));

    final result = await _repository.toggleLike(memoryId: memoryId, isLiked: isLiked);
    result.fold(
      onSuccess: (_) {},
      onFailure: (fail) {
        // Rollback state on failure
        state = AsyncData(currentMemory);
      },
    );
  }
}

@riverpod
class MemoryCommentsNotifier extends _$MemoryCommentsNotifier {
  late final MemoryRepository _repository;

  @override
  FutureOr<List<MemoryComment>> build(String memoryId) async {
    _repository = ref.watch(memoryRepositoryProvider);
    final result = await _repository.getComments(memoryId);
    return result.fold(
      onSuccess: (comments) => comments,
      onFailure: (fail) => throw Exception(fail.message),
    );
  }

  Future<Result<MemoryComment, Failure>> postComment(String content, {String? parentId}) async {
    final result = await _repository.addComment(
      memoryId: memoryId,
      content: content,
      parentId: parentId,
    );

    return result.fold(
      onSuccess: (newComment) {
        final currentComments = state.value ?? [];
        if (parentId == null) {
          state = AsyncData([...currentComments, newComment]);
        } else {
          // Add as reply
          final updated = currentComments.map((c) {
            if (c.id == parentId) {
              return c.copyWith(replies: [...c.replies, newComment]);
            }
            return c;
          }).toList();
          state = AsyncData(updated);
        }
        return Success(newComment);
      },
      onFailure: (fail) => FailureResult(fail),
    );
  }
}

@riverpod
class MemoryCreationNotifier extends _$MemoryCreationNotifier {
  late final MemoryRepository _repository;

  @override
  FutureOr<Memory?> build() {
    _repository = ref.watch(memoryRepositoryProvider);
    return null;
  }

  Future<Result<Memory, Failure>> create({
    required String title,
    required String description,
    required List<String> localImagePaths,
    required double latitude,
    required double longitude,
    required String city,
    required String country,
  }) async {
    state = const AsyncLoading();
    
    final result = await _repository.createMemory(
      title: title,
      description: description,
      localImagePaths: localImagePaths,
      latitude: latitude,
      longitude: longitude,
      city: city,
      country: country,
    );

    result.fold(
      onSuccess: (memory) {
        state = AsyncData(memory);
        // Refresh discover markers so they show up on the map
        ref.invalidate(markerNotifierProvider);
      },
      onFailure: (fail) {
        state = AsyncError(Exception(fail.message), StackTrace.current);
      },
    );

    return result;
  }
}
