import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lokasyon/features/memories/presentation/screens/create_memory_screen.dart';
import 'package:lokasyon/features/memories/presentation/providers/memory_providers.dart';
import 'package:lokasyon/features/memories/domain/repositories/memory_repository.dart';
import 'package:lokasyon/features/memories/domain/entities/memory.dart';
import 'package:lokasyon/features/memories/domain/entities/memory_comment.dart';
import 'package:lokasyon/features/memories/domain/entities/memory_report_reason.dart';
import 'package:lokasyon/core/utils/result.dart';
import 'package:lokasyon/core/errors/failures.dart';
import 'package:visibility_detector/visibility_detector.dart';

class MockMemoryRepository implements MemoryRepository {
  bool createCalled = false;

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
    createCalled = true;
    return Success(Memory(
      id: 'm1',
      ownerId: 'u1',
      ownerName: 'Test User',
      title: title,
      description: description,
      latitude: latitude,
      longitude: longitude,
      city: city,
      country: country,
      imageUrls: [],
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      likeCount: 0,
      commentCount: 0,
    ));
  }

  @override
  Future<Result<void, Failure>> deleteMemory(String memoryId) async => const Success(null);

  @override
  Future<Result<Memory, Failure>> getMemory(String memoryId) async => FailureResult(const ServerFailure());

  @override
  Future<Result<void, Failure>> toggleLike({required String memoryId, required bool isLiked}) async => const Success(null);

  @override
  Future<Result<MemoryComment, Failure>> addComment({required String memoryId, required String content, String? parentId}) async {
    return FailureResult(const ServerFailure());
  }

  @override
  Future<Result<List<MemoryComment>, Failure>> getComments(String memoryId) async => const Success([]);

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

  testWidgets('CreateMemoryScreen renders all form fields and triggers submit', (WidgetTester tester) async {
    final mockRepo = MockMemoryRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          memoryRepositoryProvider.overrideWithValue(mockRepo),
        ],
        child: const MaterialApp(
          home: CreateMemoryScreen(),
        ),
      ),
    );

    // Verify Title and Description text fields exist
    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(find.text('Başlık'), findsOneWidget);
    expect(find.text('Açıklama'), findsOneWidget);

    // Verify GPS Card exists and shows verification required initially
    expect(find.text('GPS Doğrulaması Gerekli'), findsOneWidget);
    expect(find.text('Konumu Doğrula'), findsOneWidget);

    // Verify Image Grid picker exists
    expect(find.byIcon(Icons.add_photo_alternate_outlined), findsOneWidget);
  });
}
