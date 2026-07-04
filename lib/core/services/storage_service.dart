import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'logger_service.dart';

class StorageService {
  StorageService._();

  static final FirebaseStorage _storage = FirebaseStorage.instance;

  static Future<String?> uploadFile({
    required String path,
    required File file,
    Map<String, String>? metadata,
    String? contentType,
  }) async {
    try {
      final ref = _storage.ref().child(path);
      String type = contentType ?? 'image/jpeg';
      final lower = path.toLowerCase();
      if (contentType == null) {
        if (lower.endsWith('.png')) type = 'image/png';
        if (lower.endsWith('.webp')) type = 'image/webp';
        if (lower.endsWith('.mp4')) type = 'video/mp4';
      }

      final uploadTask = ref.putFile(
        file,
        SettableMetadata(
          contentType: type,
          customMetadata: metadata,
        ),
      );

      final snapshot = await uploadTask;
      final url = await snapshot.ref.getDownloadURL();
      LoggerService.i('File uploaded successfully to: $path. Download URL: $url');
      return url;
    } catch (e, stack) {
      LoggerService.e('Failed to upload file to: $path', e, stack);
      return null;
    }
  }

  static Future<bool> deleteFile(String path) async {
    try {
      final ref = _storage.ref().child(path);
      await ref.delete();
      LoggerService.i('File deleted successfully: $path');
      return true;
    } catch (e, stack) {
      LoggerService.e('Failed to delete file: $path', e, stack);
      return false;
    }
  }
}
