
class PhotoModel {
  final String id;
  final String imagePath;
  final String name;
  final DateTime createdAt;
  final String filterName;

  const PhotoModel({
    required this.id,
    required this.imagePath,
    required this.name,
    required this.createdAt,
    this.filterName = 'Original',
  });

  PhotoModel copyWith({
    String? id,
    String? imagePath,
    String? name,
    DateTime? createdAt,
    String? filterName,
  }) {
    return PhotoModel(
      id: id ?? this.id,
      imagePath: imagePath ?? this.imagePath,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      filterName: filterName ?? this.filterName,
    );
  }
}
