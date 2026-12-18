import 'package:da_art_list/data/models/character.dart';
import 'package:da_art_list/data/models/history_event.dart';
import 'package:da_art_list/data/repositories/history_repository.dart';
import 'package:da_art_list/data/services/image_services.dart';
import 'package:flutter/foundation.dart';

import 'package:hive_ce/hive.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

class CharacterRepository {
  final Box<Character> _box;
  final Box<dynamic> _settingsBox;
  final HistoryRepository _historyRepo;

  CharacterRepository(this._historyRepo)
    : _box = Hive.box<Character>('characters'),
      _settingsBox = Hive.box<dynamic>('settings');

  ValueListenable<Box<Character>> get listenable => _box.listenable();
  List<Character> getAll() => _box.values.toList();
  Character? getById(String id) => _box.get(id);
  List<Character> getByCategory(String categoryId) =>
      _box.values.where((c) => c.categoryId == categoryId).toList();

  Future<String?> add({
    required String name,
    required String categoryId,
    required String imagePath,
    String description = '',
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'Name cannot be empty.';
    final lower = trimmed.toLowerCase();
    if (_box.values.any(
      (c) => c.categoryId == categoryId && c.name.toLowerCase() == lower,
    )) {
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
    _historyRepo.record(
      HistoryType.created,
      TargetKind.character,
      newChar.id,
      newChar.name,
    );
    return null;
  }

  Future<String?> update({
    required String id,
    required String name,
    required String imagePath,
    String? description,
  }) async {
    final existing = _box.get(id);
    if (existing == null) return 'Character not found.';
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'Name cannot be empty.';
    final lower = trimmed.toLowerCase();
    if (_box.values.any(
      (c) =>
          c.id != id &&
          c.categoryId == existing.categoryId &&
          c.name.toLowerCase() == lower,
    )) {
      return 'A character with this name already exists in this category.';
    }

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
    _historyRepo.record(
      HistoryType.edited,
      TargetKind.character,
      id,
      updated.name,
    );
    return null;
  }

  Future<String?> delete(String id) async {
    final existing = _box.get(id);
    final name = existing?.name ?? 'Unknown';
    if (existing != null) {
      if (existing.state == CharacterState.progress) {
        await _settingsBox.delete('activeCharacterId');
      }
      await ImageService.deleteImage(existing.imagePath);
    }
    await _box.delete(id);
    _historyRepo.record(HistoryType.deleted, TargetKind.character, id, name);
    return null;
  }

  Future<String?> startCharacter(String id) async {
    final character = _box.get(id);
    if (character == null) return 'Character not found.';
    if (character.state != CharacterState.todo) {
      return 'Character must be in todo state to start.';
    }
    final inProgress = _box.values.firstWhere(
      (c) => c.state == CharacterState.progress,
      orElse: () => character,
    );
    if (inProgress.id != id) {
      return 'Another character is already in progress. Finish or cancel it first.';
    }

    final now = DateTime.now();
    final updated = Character(
      id: character.id,
      name: character.name,
      categoryId: character.categoryId,
      imagePath: character.imagePath,
      description: character.description,
      state: CharacterState.progress,
      createdAt: character.createdAt,
      updatedAt: now,
      startedAt: now,
      totalWorkedSeconds: character.totalWorkedSeconds,
      completedAt: character.completedAt,
    );
    await _box.put(id, updated);
    await _settingsBox.put('activeCharacterId', id);
    _historyRepo.record(
      HistoryType.started,
      TargetKind.character,
      id,
      updated.name,
    );
    return null;
  }

  Future<String?> cancelCharacter(String id) async {
    final character = _box.get(id);
    if (character == null) return 'Character not found.';
    if (character.state != CharacterState.progress) {
      return 'Character is not in progress.';
    }

    final now = DateTime.now();
    final elapsed = character.startedAt != null
        ? now.difference(character.startedAt!).inSeconds
        : 0;
    final updated = Character(
      id: character.id,
      name: character.name,
      categoryId: character.categoryId,
      imagePath: character.imagePath,
      description: character.description,
      state: CharacterState.todo,
      createdAt: character.createdAt,
      updatedAt: now,
      startedAt: null,
      totalWorkedSeconds: character.totalWorkedSeconds + elapsed,
      completedAt: character.completedAt,
    );
    await _box.put(id, updated);
    await _settingsBox.delete('activeCharacterId');
    _historyRepo.record(
      HistoryType.cancelled,
      TargetKind.character,
      id,
      updated.name,
    );
    return null;
  }

  Future<String?> finishCharacter(String id) async {
    final character = _box.get(id);
    if (character == null) return 'Character not found.';
    if (character.state != CharacterState.progress) {
      return 'Character is not in progress.';
    }

    final now = DateTime.now();
    final elapsed = character.startedAt != null
        ? now.difference(character.startedAt!).inSeconds
        : 0;
    final updated = Character(
      id: character.id,
      name: character.name,
      categoryId: character.categoryId,
      imagePath: character.imagePath,
      description: character.description,
      state: CharacterState.done,
      createdAt: character.createdAt,
      updatedAt: now,
      startedAt: null,
      totalWorkedSeconds: character.totalWorkedSeconds + elapsed,
      completedAt: now,
    );
    await _box.put(id, updated);
    await _settingsBox.delete('activeCharacterId');
    _historyRepo.record(
      HistoryType.done,
      TargetKind.character,
      id,
      updated.name,
    );
    return null;
  }

  Future<String?> undoCharacter(String id) async {
    final character = _box.get(id);
    if (character == null) return 'Character not found.';
    if (character.state != CharacterState.done) {
      return 'Character must be in done state to undo.';
    }

    final now = DateTime.now();
    final updated = Character(
      id: character.id,
      name: character.name,
      categoryId: character.categoryId,
      imagePath: character.imagePath,
      description: character.description,
      state: CharacterState.todo,
      createdAt: character.createdAt,
      updatedAt: now,
      startedAt: character.startedAt,
      totalWorkedSeconds: character.totalWorkedSeconds,
      completedAt: null,
    );
    await _box.put(id, updated);
    _historyRepo.record(
      HistoryType.undone,
      TargetKind.character,
      id,
      updated.name,
    );
    return null;
  }

  Future<void> repairActiveState() async {
    final activeId = _settingsBox.get('activeCharacterId') as String?;
    if (activeId != null) {
      final character = _box.get(activeId);
      if (character == null || character.state != CharacterState.progress) {
        await _settingsBox.delete('activeCharacterId');
      }
    }
    final inProgressChars = _box.values
        .where((c) => c.state == CharacterState.progress)
        .toList();
    if (inProgressChars.length == 1) {
      await _settingsBox.put('activeCharacterId', inProgressChars.first.id);
    } else if (inProgressChars.isEmpty) {
      await _settingsBox.delete('activeCharacterId');
    } else {
      for (int i = 1; i < inProgressChars.length; i++) {
        final c = inProgressChars[i];
        final updated = Character(
          id: c.id,
          name: c.name,
          categoryId: c.categoryId,
          imagePath: c.imagePath,
          description: c.description,
          state: CharacterState.todo,
          createdAt: c.createdAt,
          updatedAt: DateTime.now(),
          startedAt: null,
          totalWorkedSeconds: c.totalWorkedSeconds,
          completedAt: c.completedAt,
        );
        await _box.put(c.id, updated);
      }
      await _settingsBox.put('activeCharacterId', inProgressChars.first.id);
    }
  }
}
