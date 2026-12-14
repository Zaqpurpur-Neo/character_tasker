String formatDuration(Duration d) {
  if (d.inMinutes < 1) return '<1m';
  final days = d.inDays;
  final hours = d.inHours.remainder(24);
  final minutes = d.inMinutes.remainder(60);

  final parts = <String>[];
  if (days > 0) parts.add('${days}d');
  if (hours > 0) parts.add('${hours}h');
  if (minutes > 0) parts.add('${minutes}m');

  return parts.isEmpty ? '<1m' : parts.join(' ');
}
