import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lokasyon/features/memories/presentation/screens/memory_detail_screen.dart';
import 'package:lokasyon/features/memories/presentation/providers/memory_providers.dart';
import 'package:lokasyon/features/memories/domain/repositories/memory_repository.dart';
import 'package:lokasyon/features/memories/domain/entities/memory.dart';
import 'package:lokasyon/features/memories/domain/entities/memory_comment.dart';
import 'package:lokasyon/features/memories/domain/entities/memory_report_reason.dart';
import 'package:lokasyon/core/utils/result.dart';
import 'package:lokasyon/core/errors/failures.dart';
import 'package:visibility_detector/visibility_detector.dart';

class MockMemoryRepository implements MemoryRepository {
  final Memory mockMemory;
  final List<MemoryComment> mockComments;

  MockMemoryRepository({required this.mockMemory, required this.mockComments});

  @override
  Future<Result<Memory, Failure>> getMemory(String memoryId) async {
    return Success(mockMemory);
  }

  @override
  Future<Result<List<MemoryComment>, Failure>> getComments(String memoryId) async {
    return Success(mockComments);
  }

  @override
  Future<Result<Memory, Failure>> createMemory({
    required String title,
    required String description,
    required List<String> localImagePaths,
    required double latitude,
    required double longitude,
    required String city,
    required String country,
  }) async {
    return Success(mockMemory);
  }

  @override
  Future<Result<void, Failure>> deleteMemory(String memoryId) async => const Success(null);

  @override
  Future<Result<void, Failure>> toggleLike({required String memoryId, required bool isLiked}) async => const Success(null);

  @override
  Future<Result<MemoryComment, Failure>> addComment({required String memoryId, required String content, String? parentId}) async {
    return Success(MemoryComment(
      id: 'c2',
      memoryId: memoryId,
      authorId: 'u2',
      authorName: 'Commenter',
      content: content,
      createdAt: DateTime.now(),
    ));
  }

  @override
  Future<Result<void, Failure>> reportMemory({required String memoryId, required MemoryReportReason reason, String? details}) async {
    return const Success(null);
  }

  @override
  Future<Result<void, Failure>> syncOfflineQueue() async => const Success(null);
}

void main() {
  setUpAll(() {
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
  });

  testWidgets('MemoryDetailScreen renders memory details, comments, and immutability notice', (WidgetTester tester) async {
    final mockMemory = Memory(
      id: 'm1',
      ownerId: 'u1',
      ownerName: 'TestUser',
      title: 'Memory Title',
      description: 'Memory Description text',
      latitude: 41.0,
      longitude: 29.0,
      city: 'Istanbul',
      country: 'Turkey',
      imageUrls: [],
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      likeCount: 5,
      commentCount: 2,
      isMockLocation: true,
    );

    final mockComments = [
      MemoryComment(
        id: 'c1',
        memoryId: 'm1',
        authorId: 'u2',
        authorName: 'Commenter',
        content: 'Nice memory!',
        createdAt: DateTime.now(),
      ),
    ];

    final mockRepo = MockMemoryRepository(mockMemory: mockMemory, mockComments: mockComments);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          memoryRepositoryProvider.overrideWithValue(mockRepo),
        ],
        child: const MaterialApp(
          home: MemoryDetailScreen(memoryId: 'm1'),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // Verify Title and Description
    expect(find.text('Memory Title'), findsOneWidget);
    expect(find.text('Memory Description text'), findsOneWidget);

    // Verify Immutability Notice
    expect(find.textContaining('değiştirilemez şekilde mühürlenmiştir'), findsOneWidget);

    // Verify Mock location warning
    expect(find.textContaining('sahte konum kullanımı şüphesi'), findsOneWidget);

    // Verify Comments
    expect(find.text('Nice memory!'), findsOneWidget);
  });
}
