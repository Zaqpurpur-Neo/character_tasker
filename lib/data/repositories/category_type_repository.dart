import 'package:da_art_list/data/models/category_type.dart';
import 'package:da_art_list/data/models/history_event.dart';
import 'package:da_art_list/data/repositories/history_repository.dart';
import 'package:da_art_list/data/models/category.dart' as modelCategory;
import 'package:flutter/foundation.dart';

import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:uuid/uuid.dart';

class CategoryTypeRepository {
  final Box<CategoryType> _box;
  final HistoryRepository _historyRepo;

  CategoryTypeRepository(this._historyRepo)
    : _box = Hive.box<CategoryType>('category_types');

  ValueListenable<Box<CategoryType>> get listenable => _box.listenable();
  List<CategoryType> getAll() => _box.values.toList();
  CategoryType? getById(String id) => _box.get(id);

  Future<String?> add(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'Name cannot be empty.';
    final lower = trimmed.toLowerCase();
    if (_box.values.any((t) => t.name.toLowerCase() == lower)) {
      return 'A type with this name already exists.';
    }
    final newType = CategoryType(
      id: const Uuid().v4(),
      name: trimmed,
      isDefault: false,
    );
    await _box.put(newType.id, newType);
    _historyRepo.record(
      HistoryType.created,
      TargetKind.type,
      newType.id,
      newType.name,
    );
    return null;
  }

  Future<String?> rename(String id, String newName) async {
    final trimmed = newName.trim();
    if (trimmed.isEmpty) return 'Name cannot be empty.';
    final lower = trimmed.toLowerCase();
    if (_box.values.any((t) => t.id != id && t.name.toLowerCase() == lower)) {
      return 'A type with this name already exists.';
    }
    final existing = _box.get(id);
    if (existing == null) return 'Type not found.';

    final updated = CategoryType(
      id: existing.id,
      name: trimmed,
      isDefault: existing.isDefault,
    );
    await _box.put(id, updated);
    _historyRepo.record(HistoryType.edited, TargetKind.type, id, updated.name);
    return null;
  }

  Future<String?> delete(String id) async {
    final catBox = Hive.box<modelCategory.Category>('categories');
    if (catBox.values.any((c) => c.categoryTypeId == id)) {
      return 'Cannot delete: this type is used by one or more categories.';
    }
    final existing = _box.get(id);
    final name = existing?.name ?? 'Unknown';
    await _box.delete(id);
    _historyRepo.record(HistoryType.deleted, TargetKind.type, id, name);
    return null;
  }
}
