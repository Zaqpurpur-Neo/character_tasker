import 'package:da_art_list/data/hive_registrar.g.dart';
import 'package:da_art_list/data/models/category.dart';
import 'package:da_art_list/data/models/category_type.dart';
import 'package:da_art_list/data/models/character.dart';
import 'package:da_art_list/data/models/history_event.dart';
import 'package:da_art_list/data/repositories/character_repository.dart';
import 'package:da_art_list/data/repositories/history_repository.dart';

import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:uuid/uuid.dart';

// Import the main file, NOT the .g.dart part file.
// This gives us access to the generated Hive.registerAdapters() method.

Future<void> initHive() async {
  await Hive.initFlutter();

  // Register all generated adapters in one line (Hive CE feature)
  Hive.registerAdapters();

  // Open the 4 required boxes
  await Hive.openBox<CategoryType>('category_types');
  await Hive.openBox<Category>('categories');
  await Hive.openBox<Character>('characters');
  await Hive.openBox<dynamic>('settings');
  await Hive.openBox<HistoryEvent>('history');

  // Seed default category types only if the box is empty
  final typeBox = Hive.box<CategoryType>('category_types');
  if (typeBox.isEmpty) {
    final defaultTypes = ['Games', 'V-Tuber', 'Original Character', 'Anime'];

    for (final typeName in defaultTypes) {
      final newType = CategoryType(
        id: const Uuid().v4(),
        name: typeName,
        isDefault: true,
      );
      // Rule 5: Hive key is the uuid string id
      await typeBox.put(newType.id, newType);
    }
  }

  await CharacterRepository(HistoryRepository()).repairActiveState();
}
