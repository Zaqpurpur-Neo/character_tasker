import 'package:da_art_list/data/repositories/history_repository.dart';
import 'package:da_art_list/features/history/widgets/history_tile.dart';
import 'package:da_art_list/shared/widgets/confirm_dialog.dart';
import 'package:da_art_list/shared/widgets/empty_state.dart';
import 'package:da_art_list/app/theme.dart';
import 'package:da_art_list/shared/widgets/section_label.dart';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final historyRepo = context.watch<HistoryRepository>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_outlined, size: 20),
            onSelected: (value) async {
              if (value == 'clear') {
                final confirmed = await showConfirmDialog(
                  context: context,
                  title: 'Clear History',
                  message: 'Are you sure you want to clear all history? This cannot be undone.',
                  confirmText: 'Clear',
                  isDestructive: true,
                );
                if (confirmed && context.mounted) await historyRepo.clearAll();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'clear', child: Text('Clear history')),
            ],
          ),
        ],
      ),
      body: ValueListenableBuilder(
        valueListenable: historyRepo.listenable,
        builder: (context, box, _) {
          final changes = historyRepo.getChanges(limit: 5);
          final work = historyRepo.getWork(limit: 5);

          if (changes.isEmpty && work.isEmpty) {
            return const EmptyState(
              icon: Icons.history_outlined,
              title: 'No history yet',
              subtitle: 'Your actions will appear here',
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SectionLabel(
                text: 'CHANGES',
                trailing: changes.isNotEmpty
                    ? TextButton(
                        onPressed: () => context.push('/history/changes'),
                        child: const Text('View more'),
                      )
                    : null,
              ),
              if (changes.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'No changes yet',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      color: AppColors.textDim,
                    ),
                  ),
                )
              else
                ...changes.map((e) => HistoryTile(event: e)),
              const SizedBox(height: 24),
              SectionLabel(
                text: 'WORK',
                trailing: work.isNotEmpty
                    ? TextButton(
                        onPressed: () => context.push('/history/work'),
                        child: const Text('View more'),
                      )
                    : null,
              ),
              if (work.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'No work recorded yet',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      color: AppColors.textDim,
                    ),
                  ),
                )
              else
                ...work.map((e) => HistoryTile(event: e)),
            ],
          );
        },
      ),
    );
  }
}
