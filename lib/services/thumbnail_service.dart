
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class ThumbnailService {
  static Future<String> generateThumbnail(String imagePath) async {
    if (imagePath.startsWith('assets/')) {
      return imagePath;
    }

    final file = File(imagePath);

    if (!await file.exists()) {
      throw Exception('No se encontró la fotografía: $imagePath');
    }

    final bytes = await file.readAsBytes();

    final thumbnailBytes = await Isolate.run(
      () => _processThumbnail(bytes),
    );

    final directory = await getApplicationDocumentsDirectory();
    final thumbnailDirectory = Directory(
      p.join(directory.path, 'thumbnails'),
    );

    if (!await thumbnailDirectory.exists()) {
      await thumbnailDirectory.create(recursive: true);
    }

    final fileName = '${p.basenameWithoutExtension(imagePath)}_thumb.jpg';
    final thumbnailFile = File(
      p.join(thumbnailDirectory.path, fileName),
    );

    await thumbnailFile.writeAsBytes(thumbnailBytes);

    return thumbnailFile.path;
  }

  static Uint8List _processThumbnail(Uint8List bytes) {
    final original = img.decodeImage(bytes);

    if (original == null) {
      throw Exception('No se pudo decodificar la fotografía.');
    }

    final thumbnail = img.copyResize(
      original,
      width: 400,
      height: 400,
      maintainAspect: true,
    );

    return Uint8List.fromList(
      img.encodeJpg(thumbnail, quality: 80),
    );
  }

  static Future<List<String>> generateThumbnails(
    List<String> imagePaths,
  ) {
    return Future.wait(
      imagePaths.map(generateThumbnail),
    );
  }
}
