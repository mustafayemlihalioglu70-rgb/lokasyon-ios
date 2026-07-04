import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/logger_service.dart';

class FirestoreSeeder {
  FirestoreSeeder._();

  static Future<void> clearDatabase() async {
    try {
      final firestore = FirebaseFirestore.instance;
      final collections = [
        'users',
        'memories',
        'events',
        'posts',
        'comments',
        'stories',
        'memory_reports',
        'post_likes',
        'following'
      ];

      for (final col in collections) {
        final snap = await firestore.collection(col).get();
        
        final docs = snap.docs;
        for (int i = 0; i < docs.length; i += 500) {
          final chunk = docs.sublist(i, i + 500 > docs.length ? docs.length : i + 500);
          final batch = firestore.batch();
          for (final doc in chunk) {
            batch.delete(doc.reference);
          }
          await batch.commit();
        }
        LoggerService.i('Cleared Firestore collection: $col');
      }
    } catch (e, stack) {
      LoggerService.e('Failed to clear database', e, stack);
    }
  }

  /// Seeds mock data in Firestore collections if they are completely empty.
  static Future<void> seedIfEmpty() async {
    // Disabled to start with a fresh, clean production database
    return;
  }
}
