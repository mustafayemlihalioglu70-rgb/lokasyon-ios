import 'package:permission_handler/permission_handler.dart';
import 'logger_service.dart';

class PermissionService {
  PermissionService._();

  static Future<bool> checkPermission(Permission permission) async {
    final status = await permission.status;
    LoggerService.d('Permission ${permission.toString()} status: $status');
    return status.isGranted;
  }

  static Future<bool> requestPermission(Permission permission) async {
    final status = await permission.request();
    LoggerService.i('Requested permission ${permission.toString()}, result status: $status');
    return status.isGranted;
  }

  static Future<bool> requestLocationPermission() async {
    final status = await Permission.locationWhenInUse.request();
    if (status.isGranted) {
      return true;
    } else if (status.isPermanentlyDenied) {
      await openAppSettings();
    }
    return false;
  }

  static Future<bool> requestCameraPermission() async {
    final status = await Permission.camera.request();
    if (status.isGranted) {
      return true;
    } else if (status.isPermanentlyDenied) {
      await openAppSettings();
    }
    return false;
  }

  static Future<bool> requestNotificationPermission() async {
    final status = await Permission.notification.request();
    return status.isGranted;
  }
}
