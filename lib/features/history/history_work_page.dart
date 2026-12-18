import 'package:da_art_list/data/models/history_event.dart';
import 'package:da_art_list/data/repositories/history_repository.dart';
import 'package:da_art_list/features/history/widgets/history_tile.dart';
import 'package:da_art_list/shared/widgets/empty_state.dart';
import 'package:da_art_list/app/theme.dart';
import 'package:da_art_list/shared/widgets/section_label.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class HistoryWorkPage extends StatefulWidget {
  const HistoryWorkPage({super.key});

  @override
  State<HistoryWorkPage> createState() => _HistoryWorkPageState();
}

class _HistoryWorkPageState extends State<HistoryWorkPage> {
  Set<HistoryType> _selectedTypes = {};

  @override
  Widget build(BuildContext context) {
    final historyRepo = context.watch<HistoryRepository>();

    return Scaffold(
      appBar: AppBar(title: const Text('Work')),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                _FilterChip(
                  label: 'All',
                  selected: _selectedTypes.isEmpty,
                  onTap: () => setState(() => _selectedTypes.clear()),
                ),
                const SizedBox(width: 8),
                ...[
                  HistoryType.started,
                  HistoryType.cancelled,
                  HistoryType.done,
                  HistoryType.undone,
                ].map((type) {
                  final label =
                      type.name[0].toUpperCase() + type.name.substring(1);
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _FilterChip(
                      label: label,
                      selected: _selectedTypes.contains(type),
                      onTap: () => setState(() {
                        if (_selectedTypes.contains(type)) {
                          _selectedTypes.remove(type);
                        } else {
                          _selectedTypes.add(type);
                        }
                      }),
                    ),
                  );
                }),
              ],
            ),
          ),
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: historyRepo.listenable,
              builder: (context, box, _) {
                var events = historyRepo.getWork();
                if (_selectedTypes.isNotEmpty) {
                  events = events
                      .where((e) => _selectedTypes.contains(e.type))
                      .toList();
                }

                if (events.isEmpty) {
                  return const EmptyState(
                    icon: Icons.history_outlined,
                    title: 'No work recorded',
                  );
                }

                final grouped = _groupedByDay(events);
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: grouped.length,
                  itemBuilder: (context, index) {
                    final entry = grouped.entries.elementAt(index);
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SectionLabel(text: entry.key),
                        ...entry.value.map((e) => HistoryTile(event: e)),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Map<String, List<HistoryEvent>> _groupedByDay(List<HistoryEvent> events) {
    final map = <String, List<HistoryEvent>>{};
    for (final e in events) {
      final key = _formatDayHeader(e.timestamp);
      map.putIfAbsent(key, () => []).add(e);
    }
    return map;
  }

  String _formatDayHeader(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final eventDay = DateTime(date.year, date.month, date.day);
    final diff = today.difference(eventDay).inDays;
    if (diff == 0) return 'TODAY';
    if (diff == 1) return 'YESTERDAY';
    return '${date.day} ${_monthName(date.month)} ${date.year}'.toUpperCase();
  }

  String _monthName(int month) => [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ][month - 1];
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        height: 28,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: selected ? AppColors.mintContainer : Colors.transparent,
          border: Border.all(
            color: selected ? AppColors.mint : AppColors.outlineSoft,
            width: 1,
          ),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: selected ? AppColors.mint : AppColors.textDim,
            ),
          ),
        ),
      ),
    );
  }
}
