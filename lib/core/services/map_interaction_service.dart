import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapInteractionService {
  MapInteractionService._();
  
  static final MapInteractionService instance = MapInteractionService._();

  GoogleMapController? _controller;

  /// Registers the active GoogleMapController.
  void setController(GoogleMapController controller) {
    _controller = controller;
  }

  /// Clears the controller reference (e.g. on dispose).
  void clearController() {
    _controller = null;
  }

  /// Animates the camera to the specified coordinate.
  Future<void> animateTo(double latitude, double longitude, {double? zoom}) async {
    final controller = _controller;
    if (controller == null) return;
    
    final cameraUpdate = zoom != null
        ? CameraUpdate.newLatLngZoom(LatLng(latitude, longitude), zoom)
        : CameraUpdate.newLatLng(LatLng(latitude, longitude));
        
    await controller.animateCamera(cameraUpdate);
  }

  /// Animates the camera to fit the specified bounding box.
  Future<void> fitBounds(LatLngBounds bounds, {double padding = 50.0}) async {
    final controller = _controller;
    if (controller == null) return;
    
    await controller.animateCamera(
      CameraUpdate.newLatLngBounds(bounds, padding),
    );
  }
}
