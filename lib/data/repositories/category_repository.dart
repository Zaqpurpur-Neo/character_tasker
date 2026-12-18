import 'package:da_art_list/data/models/category.dart' as modelCategory;
import 'package:da_art_list/data/models/character.dart';
import 'package:da_art_list/data/models/history_event.dart';
import 'package:da_art_list/data/repositories/history_repository.dart';
import 'package:da_art_list/data/services/image_services.dart';
import 'package:flutter/foundation.dart';

import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:uuid/uuid.dart';

class CategoryRepository {
  final Box<modelCategory.Category> _box;
  final HistoryRepository _historyRepo;

  CategoryRepository(this._historyRepo)
    : _box = Hive.box<modelCategory.Category>('categories');

  ValueListenable<Box<modelCategory.Category>> get listenable =>
      _box.listenable();
  List<modelCategory.Category> getAll() => _box.values.toList();
  modelCategory.Category? getById(String id) => _box.get(id);
  List<modelCategory.Category> getByType(String typeId) =>
      _box.values.where((c) => c.categoryTypeId == typeId).toList();

  Future<String?> add({
    required String name,
    required String categoryTypeId,
    String? imagePath,
    String? bannerImagePath,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'Name cannot be empty.';
    final lower = trimmed.toLowerCase();
    if (_box.values.any(
      (c) =>
          c.categoryTypeId == categoryTypeId && c.name.toLowerCase() == lower,
    )) {
      return 'A category with this name already exists in this type.';
    }

    final newCat = modelCategory.Category(
      id: const Uuid().v4(),
      name: trimmed,
      categoryTypeId: categoryTypeId,
      imagePath: imagePath,
      bannerImagePath: bannerImagePath,
      createdAt: DateTime.now(),
    );
    await _box.put(newCat.id, newCat);
    _historyRepo.record(
      HistoryType.created,
      TargetKind.category,
      newCat.id,
      newCat.name,
    );
    return null;
  }

  Future<String?> update({
    required String id,
    required String name,
    required String? imagePath,
    required String? bannerImagePath,
  }) async {
    final existing = _box.get(id);
    if (existing == null) return 'Category not found.';
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'Name cannot be empty.';
    final lower = trimmed.toLowerCase();
    if (_box.values.any(
      (c) =>
          c.id != id &&
          c.categoryTypeId == existing.categoryTypeId &&
          c.name.toLowerCase() == lower,
    )) {
      return 'A category with this name already exists in this type.';
    }

    if (existing.imagePath != imagePath) {
      await ImageService.deleteImage(existing.imagePath);
    }

    if (existing.bannerImagePath != bannerImagePath) {
      await ImageService.deleteImage(existing.bannerImagePath);
    }
    final updated = modelCategory.Category(
      id: existing.id,
      name: trimmed,
      categoryTypeId: existing.categoryTypeId,
      imagePath: imagePath,
      bannerImagePath: bannerImagePath,
      createdAt: existing.createdAt,
    );

    await _box.put(id, updated);
    _historyRepo.record(
      HistoryType.edited,
      TargetKind.category,
      id,
      updated.name,
    );
    return null;
  }

  Future<String?> delete(String id) async {
    final charBox = Hive.box<Character>('characters');
    if (charBox.values.any((c) => c.categoryId == id)) {
      return 'Cannot delete: this category is used by one or more characters.';
    }
    final existing = _box.get(id);
    final name = existing?.name ?? 'Unknown';
    if (existing != null) {
      await ImageService.deleteImage(existing.imagePath);
      await ImageService.deleteImage(existing.bannerImagePath);
    }
    await _box.delete(id);
    _historyRepo.record(HistoryType.deleted, TargetKind.category, id, name);
    return null;
  }
}
