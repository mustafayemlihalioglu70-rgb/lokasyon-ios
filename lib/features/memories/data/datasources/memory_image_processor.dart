import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

abstract class MemoryImageProcessor {
  Future<Map<String, File>> processImage(File originalFile, String id, int index);
}

class ClientMemoryImageProcessor implements MemoryImageProcessor {
  const ClientMemoryImageProcessor();

  @override
  Future<Map<String, File>> processImage(File originalFile, String id, int index) async {
    final bytes = await originalFile.readAsBytes();
    final tempDir = await getTemporaryDirectory();

    // 1. Process Compressed Image in background Isolate (strips EXIF implicitly)
    final compressedBytes = await compute(_compressImageIsolate, {
      'bytes': bytes,
      'maxWidth': 1080,
    });
    final compressedFile = File('${tempDir.path}/${id}_compressed_$index.jpg');
    await compressedFile.writeAsBytes(compressedBytes);

    // 2. Process Thumbnail in background Isolate (for the first image in list)
    final thumbBytes = await compute(_resizeImageIsolate, {
      'bytes': bytes,
      'width': 400,
      'height': 300,
    });
    final thumbFile = File('${tempDir.path}/${id}_thumb_$index.jpg');
    await thumbFile.writeAsBytes(thumbBytes);

    return {
      'compressed': compressedFile,
      'thumbnail': thumbFile,
    };
  }
}

// Isolate top-level functions to avoid UI jank
Uint8List _compressImageIsolate(Map<String, dynamic> params) {
  final bytes = params['bytes'] as Uint8List;
  final maxWidth = params['maxWidth'] as int;

  final image = img.decodeImage(bytes);
  if (image == null) return bytes;

  // Resize if wider than maxWidth
  img.Image processed = image;
  if (image.width > maxWidth) {
    processed = img.copyResize(image, width: maxWidth);
  }

  // Encode to Jpg which strips EXIF metadata automatically (since it doesn't write EXIF header tags by default)
  return Uint8List.fromList(img.encodeJpg(processed, quality: 80));
}

Uint8List _resizeImageIsolate(Map<String, dynamic> params) {
  final bytes = params['bytes'] as Uint8List;
  final width = params['width'] as int;
  final height = params['height'] as int;

  final image = img.decodeImage(bytes);
  if (image == null) return bytes;

  final resized = img.copyResize(image, width: width, height: height);
  return Uint8List.fromList(img.encodeJpg(resized, quality: 75));
}
