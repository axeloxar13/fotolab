
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/photo_model.dart';

class PhotoProvider extends ChangeNotifier {
  static const String _storageKey = 'fotolab_photos';

  List<PhotoModel> _photos = [];
  bool _isLoading = true;

  List<PhotoModel> get photos => List.unmodifiable(_photos);
  bool get isLoading => _isLoading;

  PhotoProvider() {
    loadPhotos();
  }

  Future<String> _getPhotosDirectory() async {
    final directory = await getApplicationDocumentsDirectory();

    final photosDirectory = Directory(
      p.join(directory.path, 'photos'),
    );

    if (!await photosDirectory.exists()) {
      await photosDirectory.create(recursive: true);
    }

    return photosDirectory.path;
  }

  Future<String> _resolveImagePath(String savedPath) async {
    if (savedPath.startsWith('assets/')) {
      return savedPath;
    }

    final photosDirectory = await _getPhotosDirectory();
    final fileName = p.basename(savedPath);

    return p.join(photosDirectory, fileName);
  }

  Future<void> loadPhotos() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedPhotos = prefs.getStringList(_storageKey);

      if (savedPhotos != null) {
        final loadedPhotos = <PhotoModel>[];

        for (final item in savedPhotos) {
          final data = jsonDecode(item) as Map<String, dynamic>;

          final storedPath = data['imagePath'] as String;
          final resolvedPath = await _resolveImagePath(storedPath);

          final photo = PhotoModel(
            id: data['id'] as String,
            imagePath: resolvedPath,
            name: data['name'] as String,
            createdAt: DateTime.parse(data['createdAt'] as String),
            filterName: data['filterName'] as String? ?? 'Original',
          );

          loadedPhotos.add(photo);

          if (!resolvedPath.startsWith('assets/')) {
            debugPrint(
              'FOTO: $resolvedPath | EXISTE: ${File(resolvedPath).existsSync()}',
            );
          }
        }

        _photos = loadedPhotos;
        await _savePhotos();
      } else {
        _photos = [
          PhotoModel(
            id: '1',
            imagePath: 'assets/images/sample_1.jpg',
            name: 'Fotografía 1',
            createdAt: DateTime.now(),
          ),
          PhotoModel(
            id: '2',
            imagePath: 'assets/images/sample_2.jpg',
            name: 'Fotografía 2',
            createdAt: DateTime.now(),
          ),
          PhotoModel(
            id: '3',
            imagePath: 'assets/images/sample_3.jpg',
            name: 'Fotografía 3',
            createdAt: DateTime.now(),
          ),
        ];

        await _savePhotos();
      }
    } catch (error, stackTrace) {
      debugPrint('ERROR AL CARGAR FOTOGRAFÍAS: $error');
      debugPrint('$stackTrace');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _savePhotos() async {
    final prefs = await SharedPreferences.getInstance();

    final encodedPhotos = _photos.map((photo) {
      final storedPath = photo.imagePath.startsWith('assets/')
          ? photo.imagePath
          : p.basename(photo.imagePath);

      return jsonEncode({
        'id': photo.id,
        'imagePath': storedPath,
        'name': photo.name,
        'createdAt': photo.createdAt.toIso8601String(),
        'filterName': photo.filterName,
      });
    }).toList();

    await prefs.setStringList(_storageKey, encodedPhotos);
  }

  PhotoModel? getPhotoById(String id) {
    try {
      return _photos.firstWhere((photo) => photo.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> addPhoto({
    required String imagePath,
    required String name,
    String filterName = 'Original',
  }) async {
    final photo = PhotoModel(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      imagePath: imagePath,
      name: name,
      createdAt: DateTime.now(),
      filterName: filterName,
    );

    _photos.insert(0, photo);
    notifyListeners();

    await _savePhotos();
  }

  Future<void> removePhoto(String id) async {
    _photos.removeWhere((photo) => photo.id == id);
    notifyListeners();

    await _savePhotos();
  }
}
