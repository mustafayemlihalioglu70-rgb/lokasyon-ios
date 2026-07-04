import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

abstract class AvatarProcessor {
  /// Processes the [originalFile] and returns a map of resolution keys to local Files.
  /// Standard keys: 'thumbnail', 'medium', 'original'.
  Future<Map<String, File>> processAvatar(File originalFile, String uid);
}

class ClientAvatarProcessor implements AvatarProcessor {
  const ClientAvatarProcessor();

  @override
  Future<Map<String, File>> processAvatar(File originalFile, String uid) async {
    final bytes = await originalFile.readAsBytes();
    final tempDir = Directory.systemTemp;

    // 1. Process Thumbnail in background Isolate
    final thumbBytes = await compute(_resizeImageIsolate, {
      'bytes': bytes,
      'width': 150,
      'height': 150,
    });
    final thumbFile = File('${tempDir.path}/${uid}_thumb.jpg');
    await thumbFile.writeAsBytes(thumbBytes);

    // 2. Process Medium in background Isolate
    final mediumBytes = await compute(_resizeImageIsolate, {
      'bytes': bytes,
      'width': 400,
      'height': 400,
    });
    final mediumFile = File('${tempDir.path}/${uid}_medium.jpg');
    await mediumFile.writeAsBytes(mediumBytes);

    return {
      'original': originalFile,
      'thumbnail': thumbFile,
      'medium': mediumFile,
    };
  }
}

// Isolate top-level function to keep main thread perfectly responsive
Uint8List _resizeImageIsolate(Map<String, dynamic> params) {
  final bytes = params['bytes'] as Uint8List;
  final width = params['width'] as int;
  final height = params['height'] as int;

  final image = img.decodeImage(bytes);
  if (image == null) return bytes;

  final resized = img.copyResize(image, width: width, height: height);
  return Uint8List.fromList(img.encodeJpg(resized, quality: 75));
}
