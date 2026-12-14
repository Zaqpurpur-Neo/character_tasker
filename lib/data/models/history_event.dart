enum HistoryType {
  created,
  edited,
  deleted, // "manage" section
  started,
  done,
  undone,
  cancelled, // "work" section
}

enum TargetKind { character, category, categoryType }

class HistoryEvent {
  final String id;
  final HistoryType type;
  final TargetKind targetKind;
  final String targetId;
  final String targetName; // snapshot of the name at that time
  final DateTime timestamp;

  const HistoryEvent({
    required this.id,
    required this.type,
    required this.targetKind,
    required this.targetId,
    required this.targetName,
    required this.timestamp,
  });
}
