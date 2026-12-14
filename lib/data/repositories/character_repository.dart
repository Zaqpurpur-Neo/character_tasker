import 'package:da_art_list/data/services/image_services.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_ce_flutter/adapters.dart';
import 'package:uuid/uuid.dart';

import '../models/character.dart';

class CharacterRepository {
  final Box<Character> _box;

  CharacterRepository() : _box = Hive.box<Character>('characters');

  ValueListenable<Box<Character>> get listenable => _box.listenable();

  List<Character> getAll() => _box.values.toList();

  Character? getById(String id) => _box.get(id);

  List<Character> getByCategory(String categoryId) {
    return _box.values.where((c) => c.categoryId == categoryId).toList();
  }

  Future<String?> add({
    required String name,
    required String categoryId,
    required String imagePath,
    String description = '',
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'Name cannot be empty.';

    final lower = trimmed.toLowerCase();
    final exists = _box.values.any(
      (c) => c.categoryId == categoryId && c.name.toLowerCase() == lower,
    );
    if (exists) {
      return 'A character with this name already exists in this category.';
    }

    final now = DateTime.now();
    final newChar = Character(
      id: const Uuid().v4(),
      name: trimmed,
      categoryId: categoryId,
      imagePath: imagePath,
      description: description,
      state: CharacterState.todo,
      createdAt: now,
      updatedAt: now,
    );
    await _box.put(newChar.id, newChar);
    return null;
  }

  Future<String?> update({
    required String id,
    required String name,
    required String imagePath,
    String? description, // If null, keeps the existing description
  }) async {
    final existing = _box.get(id);
    if (existing == null) return 'Character not found.';

    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'Name cannot be empty.';

    final lower = trimmed.toLowerCase();
    final exists = _box.values.any(
      (c) =>
          c.id != id &&
          c.categoryId == existing.categoryId &&
          c.name.toLowerCase() == lower,
    );
    if (exists) {
      return 'A character with this name already exists in this category.';
    }

    // Delete old image from storage if it is being replaced
    if (existing.imagePath != imagePath) {
      await ImageService.deleteImage(existing.imagePath);
    }

    final updated = Character(
      id: existing.id,
      name: trimmed,
      categoryId: existing.categoryId,
      imagePath: imagePath,
      description: description ?? existing.description,
      state: existing.state,
      createdAt: existing.createdAt,
      updatedAt: DateTime.now(),
      startedAt: existing.startedAt,
      totalWorkedSeconds: existing.totalWorkedSeconds,
      completedAt: existing.completedAt,
    );
    await _box.put(id, updated);
    return null;
  }

  Future<String?> delete(String id) async {
    final existing = _box.get(id);
    if (existing != null) {
      await ImageService.deleteImage(existing.imagePath);
    }
    await _box.delete(id);
    return null;
  }
}
