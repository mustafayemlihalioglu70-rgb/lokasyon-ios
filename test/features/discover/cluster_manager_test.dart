import 'package:flutter_test/flutter_test.dart';
import 'package:lokasyon/features/discover/domain/entities/discover_marker.dart';
import 'package:lokasyon/features/discover/presentation/utils/cluster_manager.dart';

void main() {
  group('ClusterManager', () {
    final manager = PixelClusterManager(clusterRadiusPixels: 64.0);

    final m1 = DiscoverMarker(
      id: '1',
      title: 'Mekan 1',
      description: 'Aciklama 1',
      latitude: 41.0082,
      longitude: 28.9784,
      type: DiscoverMarkerType.business,
      geohash: 'sxk97c',
    );

    final m2 = DiscoverMarker(
      id: '2',
      title: 'Mekan 2',
      description: 'Aciklama 2',
      latitude: 41.0083, // extremely close to m1
      longitude: 28.9785,
      type: DiscoverMarkerType.business,
      geohash: 'sxk97c',
    );

    final m3 = DiscoverMarker(
      id: '3',
      title: 'Mekan 3',
      description: 'Aciklama 3',
      latitude: 39.9208, // very far away (Ankara)
      longitude: 32.8541,
      type: DiscoverMarkerType.business,
      geohash: 'snb61y',
    );

    test('should cluster markers that are close to each other in pixel space', () {
      final clusters = manager.cluster(
        markers: [m1, m2, m3],
        zoom: 12.0,
      );

      // We expect 2 clusters:
      // One containing [m1, m2] and one containing [m3]
      expect(clusters.length, 2);
      
      final bigCluster = clusters.firstWhere((c) => c.markers.length > 1);
      expect(bigCluster.markers.length, 2);
      expect(bigCluster.markers.contains(m1), true);
      expect(bigCluster.markers.contains(m2), true);
      
      final singleCluster = clusters.firstWhere((c) => c.markers.length == 1);
      expect(singleCluster.markers.first, m3);
    });

    test('should disable clustering at high zoom levels to let user click individual pins', () {
      final clusters = manager.cluster(
        markers: [m1, m2, m3],
        zoom: 18.0, // High zoom level
      );

      // We expect 3 individual clusters (one for each marker)
      expect(clusters.length, 3);
      expect(clusters.every((c) => c.markers.length == 1), true);
    });
  });
}
