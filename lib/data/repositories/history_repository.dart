import 'package:da_art_list/data/models/history_event.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:uuid/uuid.dart';

class HistoryRepository {
  final Box<HistoryEvent> _box;

  HistoryRepository() : _box = Hive.box<HistoryEvent>('history');

  ValueListenable<Box<HistoryEvent>> get listenable => _box.listenable();

  void record(
    HistoryType type,
    TargetKind kind,
    String targetId,
    String targetName,
  ) {
    final event = HistoryEvent(
      id: const Uuid().v4(),
      type: type,
      kind: kind,
      targetId: targetId,
      targetName: targetName,
      timestamp: DateTime.now(),
    );
    _box.put(event.id, event);
  }

  List<HistoryEvent> getChanges({int? limit}) {
    final changeTypes = {
      HistoryType.created,
      HistoryType.edited,
      HistoryType.deleted,
    };
    var events = _box.values
        .where((e) => changeTypes.contains(e.type))
        .toList();
    events.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    if (limit != null && events.length > limit) {
      events = events.sublist(0, limit);
    }
    return events;
  }

  List<HistoryEvent> getWork({int? limit}) {
    final workTypes = {
      HistoryType.started,
      HistoryType.done,
      HistoryType.undone,
      HistoryType.cancelled,
    };
    var events = _box.values.where((e) => workTypes.contains(e.type)).toList();
    events.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    if (limit != null && events.length > limit) {
      events = events.sublist(0, limit);
    }
    return events;
  }

  Future<void> clearAll() async {
    await _box.clear();
  }
}
