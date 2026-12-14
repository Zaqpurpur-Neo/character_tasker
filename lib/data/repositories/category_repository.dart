import 'package:da_art_list/data/services/image_services.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive.dart';
import 'package:hive_ce_flutter/adapters.dart';
import 'package:uuid/uuid.dart';

import '../models/category.dart' as models;
import '../models/character.dart';

class CategoryRepository {
  final Box<models.Category> _box;

  CategoryRepository() : _box = Hive.box<models.Category>('categories');

  ValueListenable<Box<models.Category>> get listenable => _box.listenable();

  List<models.Category> getAll() => _box.values.toList();

  models.Category? getById(String id) => _box.get(id);

  List<models.Category> getByType(String typeId) {
    return _box.values.where((c) => c.categoryTypeId == typeId).toList();
  }

  Future<String?> add({
    required String name,
    required String categoryTypeId,
    String? imagePath,
    String? bannerImagePath,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'Name cannot be empty.';

    final lower = trimmed.toLowerCase();
    final exists = _box.values.any(
      (c) =>
          c.categoryTypeId == categoryTypeId && c.name.toLowerCase() == lower,
    );
    if (exists) {
      return 'A category with this name already exists in this type.';
    }

    final newCat = models.Category(
      id: const Uuid().v4(),
      name: trimmed,
      categoryTypeId: categoryTypeId,
      imagePath: imagePath,
      bannerImagePath: bannerImagePath,
      createdAt: DateTime.now(),
    );
    await _box.put(newCat.id, newCat);
    return null;
  }

  Future<String?> update({
    required String id,
    required String name,
    // Made required so the caller must explicitly pass the current or new path,
    // preventing accidental deletion if the parameter is omitted.
    required String? imagePath,
    required String? bannerImagePath,
  }) async {
    final existing = _box.get(id);
    if (existing == null) return 'Category not found.';

    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'Name cannot be empty.';

    final lower = trimmed.toLowerCase();
    final exists = _box.values.any(
      (c) =>
          c.id != id &&
          c.categoryTypeId == existing.categoryTypeId &&
          c.name.toLowerCase() == lower,
    );
    if (exists) {
      return 'A category with this name already exists in this type.';
    }

    // Delete old images from storage if they are being replaced or removed
    if (existing.imagePath != imagePath) {
      await ImageService.deleteImage(existing.imagePath);
    }
    if (existing.bannerImagePath != bannerImagePath) {
      await ImageService.deleteImage(existing.bannerImagePath);
    }

    final updated = models.Category(
      id: existing.id,
      name: trimmed,
      categoryTypeId: existing.categoryTypeId,
      imagePath: imagePath,
      bannerImagePath: bannerImagePath,
      createdAt: existing.createdAt,
    );
    await _box.put(id, updated);
    return null;
  }

  Future<String?> delete(String id) async {
    final charBox = Hive.box<Character>('characters');
    final used = charBox.values.any((c) => c.categoryId == id);
    if (used) {
      return 'Cannot delete: this category is used by one or more characters.';
    }

    final existing = _box.get(id);
    if (existing != null) {
      await ImageService.deleteImage(existing.imagePath);
      await ImageService.deleteImage(existing.bannerImagePath);
    }

    await _box.delete(id);
    return null;
  }
}
