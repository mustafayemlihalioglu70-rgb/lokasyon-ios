import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/services/logger_service.dart';
import '../../../../core/utils/geohash_helper.dart';
import '../models/discover_marker_model.dart';

abstract class DiscoverRemoteDataSource {
  Future<List<DiscoverMarkerModel>> getMarkersInGeohashes({
    required List<String> geohashes,
    required String collection,
    required int limit,
    Map<String, DocumentSnapshot>? cursors,
    Map<String, DocumentSnapshot>? outCursors,
  });

  Future<DiscoverMarkerModel?> getMarkerDetail({
    required String id,
    required String type,
  });
}

class DiscoverRemoteDataSourceImpl implements DiscoverRemoteDataSource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Future<List<DiscoverMarkerModel>> getMarkersInGeohashes({
    required List<String> geohashes,
    required String collection,
    required int limit,
    Map<String, DocumentSnapshot>? cursors,
    Map<String, DocumentSnapshot>? outCursors,
  }) async {
    try {
      final List<DiscoverMarkerModel> results = [];
      final List<Future<QuerySnapshot>> futures = [];
      final List<String> activeGeohashes = [];

      for (final gh in geohashes) {
        var query = _firestore
            .collection(collection)
            .orderBy('geohash')
            .startAt([gh])
            .endAt(['$gh\uf8ff']);

        final cursor = cursors?[gh];
        if (cursor != null) {
          query = query.startAfterDocument(cursor);
        }

        // Divide limit across geohashes, but ensure at least a small chunk per query
        final int queryLimit = (limit / geohashes.length).ceil().clamp(5, 20);
        query = query.limit(queryLimit);

        futures.add(query.get());
        activeGeohashes.add(gh);
      }

      final snapshots = await Future.wait(futures);

      for (int i = 0; i < snapshots.length; i++) {
        final snapshot = snapshots[i];
        final gh = activeGeohashes[i];

        if (snapshot.docs.isNotEmpty) {
          if (outCursors != null) {
            outCursors[gh] = snapshot.docs.last;
          }

          for (final doc in snapshot.docs) {
            if (doc.data() != null) {
              try {
                final data = doc.data() as Map<String, dynamic>;
                String markerType = 'memory';
                if (collection == 'events') {
                  markerType = 'event';
                } else if (collection == 'businesses') {
                  markerType = data['isSponsored'] == true ? 'sponsoredBusiness' : 'business';
                }

                final imageUrlsList = data['imageUrls'] as List<dynamic>?;
                final firstImageUrl = (imageUrlsList != null && imageUrlsList.isNotEmpty)
                    ? imageUrlsList.first as String?
                    : null;

                final String title = (data['title'] ?? data['name'] ?? data['caption'] ?? data['eventName'] ?? 'Lokasyon').toString();
                final String description = (data['description'] ?? data['caption'] ?? data['text'] ?? data['address'] ?? data['content'] ?? '').toString();
                final double lat = ((data['latitude'] ?? data['lat'] ?? 0.0) as num).toDouble();
                final double lng = ((data['longitude'] ?? data['lng'] ?? 0.0) as num).toDouble();
                final String docGeohash = (data['geohash'] ?? GeohashHelper.encode(lat, lng)).toString();

                results.add(
                  DiscoverMarkerModel.fromJson({
                    ...data,
                    'id': doc.id,
                    'title': title,
                    'description': description,
                    'latitude': lat,
                    'longitude': lng,
                    'geohash': docGeohash,
                    'type': data['type'] ?? markerType,
                    'imageUrl': data['imageUrl'] ?? firstImageUrl,
                  }),
                );
              } catch (docErr) {
                LoggerService.w('Failed to parse doc ${doc.id} in $collection: $docErr');
              }
            }
          }
        }
      }

      // Fallback: If geohash query returned empty, fetch recent documents from collection
      if (results.isEmpty) {
        final fallbackSnap = await _firestore.collection(collection).limit(limit).get();
        for (final doc in fallbackSnap.docs) {
          try {
            final data = doc.data();
              String markerType = 'memory';
              if (collection == 'events') {
                markerType = 'event';
              } else if (collection == 'businesses') {
                markerType = data['isSponsored'] == true ? 'sponsoredBusiness' : 'business';
              }

              final imageUrlsList = data['imageUrls'] as List<dynamic>?;
              final firstImageUrl = (imageUrlsList != null && imageUrlsList.isNotEmpty)
                  ? imageUrlsList.first as String?
                  : null;

              final String title = (data['title'] ?? data['name'] ?? data['caption'] ?? data['eventName'] ?? 'Lokasyon').toString();
              final String description = (data['description'] ?? data['caption'] ?? data['text'] ?? data['address'] ?? data['content'] ?? '').toString();
              final double lat = ((data['latitude'] ?? data['lat'] ?? 0.0) as num).toDouble();
              final double lng = ((data['longitude'] ?? data['lng'] ?? 0.0) as num).toDouble();
              final String docGeohash = (data['geohash'] ?? GeohashHelper.encode(lat, lng)).toString();

              results.add(
                DiscoverMarkerModel.fromJson({
                  ...data,
                  'id': doc.id,
                  'title': title,
                  'description': description,
                  'latitude': lat,
                  'longitude': lng,
                  'geohash': docGeohash,
                  'type': data['type'] ?? markerType,
                  'imageUrl': data['imageUrl'] ?? firstImageUrl,
                }),
              );
            } catch (docErr) {
              LoggerService.w('Failed to parse fallback doc ${doc.id} in $collection: $docErr');
            }
          }
        }

      return results;
    } catch (e, stack) {
      LoggerService.e('Failed to fetch markers from remote collection: $collection', e, stack);
      return [];
    }
  }

  @override
  Future<DiscoverMarkerModel?> getMarkerDetail({
    required String id,
    required String type,
  }) async {
    try {
      String collection = 'memories';
      if (type == 'event') {
        collection = 'events';
      } else if (type == 'business' || type == 'sponsoredBusiness') {
        collection = 'businesses';
      }

      final doc = await _firestore.collection(collection).doc(id).get();
      if (!doc.exists || doc.data() == null) return null;

      final data = doc.data() as Map<String, dynamic>;
      final imageUrlsList = data['imageUrls'] as List<dynamic>?;
      final firstImageUrl = (imageUrlsList != null && imageUrlsList.isNotEmpty)
          ? imageUrlsList.first as String?
          : null;

      final String title = (data['title'] ?? data['name'] ?? data['caption'] ?? data['eventName'] ?? 'Lokasyon').toString();
      final String description = (data['description'] ?? data['caption'] ?? data['text'] ?? data['address'] ?? data['content'] ?? '').toString();
      final double lat = ((data['latitude'] ?? data['lat'] ?? 0.0) as num).toDouble();
      final double lng = ((data['longitude'] ?? data['lng'] ?? 0.0) as num).toDouble();
      final String docGeohash = (data['geohash'] ?? GeohashHelper.encode(lat, lng)).toString();

      return DiscoverMarkerModel.fromJson({
        ...data,
        'id': doc.id,
        'title': title,
        'description': description,
        'latitude': lat,
        'longitude': lng,
        'geohash': docGeohash,
        'type': data['type'] ?? type,
        'imageUrl': data['imageUrl'] ?? firstImageUrl,
      });
    } catch (e, stack) {
      LoggerService.e('Failed to fetch marker detail: $type / $id', e, stack);
      return null;
    }
  }
}
