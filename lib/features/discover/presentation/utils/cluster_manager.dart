import 'dart:math';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../domain/entities/discover_marker.dart';

class ClusterItem {
  final DiscoverMarker marker;
  final double pixelX;
  final double pixelY;
  bool isClustered = false;

  ClusterItem({
    required this.marker,
    required this.pixelX,
    required this.pixelY,
  });
}

class MapCluster {
  final List<DiscoverMarker> markers = [];
  double centerX;
  double centerY;

  MapCluster({
    required double initialX,
    required double initialY,
    required DiscoverMarker initialMarker,
  })  : centerX = initialX,
        centerY = initialY {
    markers.add(initialMarker);
  }

  void add(ClusterItem item) {
    markers.add(item.marker);
    // Recalculate running center coordinates of the cluster
    centerX = (centerX * (markers.length - 1) + item.pixelX) / markers.length;
    centerY = (centerY * (markers.length - 1) + item.pixelY) / markers.length;
    item.isClustered = true;
  }

  LatLng get centerLatLng {
    // Return average lat/lng of all markers in the cluster
    double totalLat = 0.0;
    double totalLng = 0.0;
    for (final m in markers) {
      totalLat += m.latitude;
      totalLng += m.longitude;
    }
    return LatLng(totalLat / markers.length, totalLng / markers.length);
  }
}

class PixelClusterManager {
  final double clusterRadiusPixels;

  PixelClusterManager({this.clusterRadiusPixels = 64.0});

  /// Clusters the given list of markers based on screen pixel distance at the current zoom level.
  List<MapCluster> cluster({
    required List<DiscoverMarker> markers,
    required double zoom,
    double maxClusterZoom = 17.0,
  }) {
    if (markers.isEmpty) return [];

    // If zoomed in beyond the threshold, do not cluster
    if (zoom >= maxClusterZoom) {
      return markers.map((m) {
        final pixels = _latLngToPixels(m.latitude, m.longitude, zoom);
        return MapCluster(
          initialX: pixels[0],
          initialY: pixels[1],
          initialMarker: m,
        );
      }).toList();
    }

    // 1. Convert all markers to pixel coordinates
    final List<ClusterItem> items = markers.map((m) {
      final pixels = _latLngToPixels(m.latitude, m.longitude, zoom);
      return ClusterItem(
        marker: m,
        pixelX: pixels[0],
        pixelY: pixels[1],
      );
    }).toList();

    final List<MapCluster> clusters = [];

    // 2. Perform greedy pixel distance clustering
    for (final item in items) {
      if (item.isClustered) continue;

      MapCluster? closestCluster;
      double minDistance = double.maxFinite;

      for (final cluster in clusters) {
        final double dist = _distance(
          item.pixelX,
          item.pixelY,
          cluster.centerX,
          cluster.centerY,
        );

        if (dist < clusterRadiusPixels && dist < minDistance) {
          closestCluster = cluster;
          minDistance = dist;
        }
      }

      if (closestCluster != null) {
        closestCluster.add(item);
      } else {
        final newCluster = MapCluster(
          initialX: item.pixelX,
          initialY: item.pixelY,
          initialMarker: item.marker,
        );
        item.isClustered = true;
        clusters.add(newCluster);
      }
    }

    return clusters;
  }

  static List<double> _latLngToPixels(double lat, double lng, double zoom) {
    final double mapSize = 256.0 * pow(2.0, zoom);
    
    // Mercator X
    final double x = (lng + 180.0) * (mapSize / 360.0);
    
    // Mercator Y
    final double latRad = lat * pi / 180.0;
    final double sinLat = sin(latRad).clamp(-0.9999, 0.9999);
    final double y = (0.5 - log((1.0 + sinLat) / (1.0 - sinLat)) / (4.0 * pi)) * mapSize;

    return [x, y];
  }

  static double _distance(double x1, double y1, double x2, double y2) {
    final double dx = x1 - x2;
    final double dy = y1 - y2;
    return sqrt(dx * dx + dy * dy);
  }
}
