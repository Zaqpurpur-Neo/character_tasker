enum HistoryType { created, edited, deleted, started, cancelled, done, undone }

enum TargetKind { type, category, character }

class HistoryEvent {
  final String id;
  final HistoryType type;
  final TargetKind kind;
  final String targetId;
  final String targetName;
  final DateTime timestamp;

  HistoryEvent({
    required this.id,
    required this.type,
    required this.kind,
    required this.targetId,
    required this.targetName,
    required this.timestamp,
  });
}
