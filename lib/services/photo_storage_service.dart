import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class PhotoStorageService {
  Future<String> saveImage(File imageFile) async {
    final directory = await getApplicationDocumentsDirectory();

    final photosDirectory = Directory(
      p.join(directory.path, 'photos'),
    );

    if (!await photosDirectory.exists()) {
      await photosDirectory.create(recursive: true);
    }

    final extension = p.extension(imageFile.path);

    final fileName =
        '${DateTime.now().microsecondsSinceEpoch}$extension';

    final destinationPath = p.join(
      photosDirectory.path,
      fileName,
    );

    final savedFile = await imageFile.copy(destinationPath);

    if (!await savedFile.exists()) {
      throw Exception('No se pudo guardar la fotografía.');
    }

    return savedFile.path;
  }

  Future<String> saveImageBytes(
    List<int> imageBytes,
  ) async {
    final directory = await getApplicationDocumentsDirectory();

    final photosDirectory = Directory(
      p.join(directory.path, 'photos'),
    );

    if (!await photosDirectory.exists()) {
      await photosDirectory.create(recursive: true);
    }

    final fileName =
        '${DateTime.now().microsecondsSinceEpoch}.jpg';

    final destinationPath = p.join(
      photosDirectory.path,
      fileName,
    );

    final savedFile = File(destinationPath);

    await savedFile.writeAsBytes(imageBytes, flush: true);

    if (!await savedFile.exists()) {
      throw Exception('No se pudo guardar la fotografía editada.');
    }

    return savedFile.path;
  }
}