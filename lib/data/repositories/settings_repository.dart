import 'package:flutter/foundation.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';

class SettingsRepository {
  final Box<dynamic> _box;

  SettingsRepository() : _box = Hive.box<dynamic>('settings');

  ValueListenable<Box<dynamic>> get listenable => _box.listenable();

  String? get activeCharacterId => _box.get('activeCharacterId') as String?;

  Future<void> setActiveCharacterId(String? id) async {
    if (id == null) {
      await _box.delete('activeCharacterId');
    } else {
      await _box.put('activeCharacterId', id);
    }
  }
}
