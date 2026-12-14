import 'package:flutter/foundation.dart';
import 'package:hive_ce_flutter/adapters.dart';
import 'package:uuid/uuid.dart';

import '../models/category_type.dart';
import '../models/category.dart' as models;

class CategoryTypeRepository {
  final Box<CategoryType> _box;

  CategoryTypeRepository() : _box = Hive.box<CategoryType>('category_types');

  // Expose the box as a ValueListenable so widgets can rebuild when data changes
  ValueListenable<Box<CategoryType>> get listenable => _box.listenable();

  List<CategoryType> getAll() => _box.values.toList();

  CategoryType? getById(String id) => _box.get(id);

  Future<String?> add(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'Name cannot be empty.';

    final lower = trimmed.toLowerCase();
    final exists = _box.values.any((t) => t.name.toLowerCase() == lower);
    if (exists) return 'A type with this name already exists.';

    final newType = CategoryType(
      id: const Uuid().v4(),
      name: trimmed,
      isDefault: false,
    );
    await _box.put(newType.id, newType);
    return null; // null means success
  }

  Future<String?> rename(String id, String newName) async {
    final trimmed = newName.trim();
    if (trimmed.isEmpty) return 'Name cannot be empty.';

    final lower = trimmed.toLowerCase();
    // Check for duplicates, excluding the current item being renamed
    final exists = _box.values.any(
      (t) => t.id != id && t.name.toLowerCase() == lower,
    );
    if (exists) return 'A type with this name already exists.';

    final existing = _box.get(id);
    if (existing == null) return 'Type not found.';

    final updated = CategoryType(
      id: existing.id,
      name: trimmed,
      isDefault: existing.isDefault,
    );
    await _box.put(id, updated);
    return null;
  }

  Future<String?> delete(String id) async {
    final catBox = Hive.box<models.Category>('categories');
    final used = catBox.values.any((c) => c.categoryTypeId == id);
    if (used) {
      return 'Cannot delete: this type is used by one or more categories.';
    }

    await _box.delete(id);
    return null;
  }
}
