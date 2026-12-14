class Category {
  final String id;
  final String name;
  final String categoryTypeId;
  final String? imagePath;
  final String? bannerImagePath;
  final DateTime createdAt;

  Category({
    required this.id,
    required this.name,
    required this.categoryTypeId,
    this.imagePath,
    this.bannerImagePath,
    required this.createdAt,
  });
}
