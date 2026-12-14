import 'dart:async';

import 'package:da_art_list/data/models/character.dart';
import 'package:da_art_list/data/repositories/category_repository.dart';
import 'package:da_art_list/data/repositories/character_repository.dart';
import 'package:da_art_list/data/repositories/settings_repository.dart';
import 'package:da_art_list/features/characters/character_filter.dart';
import 'package:da_art_list/features/characters/widgets/character_card.dart';
import 'package:da_art_list/features/characters/widgets/character_filter_sheet.dart';
import 'package:da_art_list/shared/widgets/confirm_dialog.dart';
import 'package:da_art_list/shared/widgets/empty_state.dart';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class CharacterListPage extends StatefulWidget {
  const CharacterListPage({super.key});

  @override
  State<CharacterListPage> createState() => _CharacterListPageState();
}

class _CharacterListPageState extends State<CharacterListPage> {
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String value, CharacterFilter filter) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () {
      filter.searchText = value;
      filter.notifyListeners();
    });
  }

  void _showFilterSheet(BuildContext context) {
    final filter = context.read<CharacterFilter>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => CharacterFilterSheet(filter: filter),
    );
  }

  @override
  Widget build(BuildContext context) {
    final charRepo = context.watch<CharacterRepository>();
    final catRepo = context.watch<CategoryRepository>();
    final settingsRepo = context.watch<SettingsRepository>();
    final filter = context.watch<CharacterFilter>();
    final activeId = settingsRepo.activeCharacterId;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Characters'),
        actions: [
          IconButton(
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.filter_alt_outlined),
                if (filter.hasActiveFilters)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.error,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
            onPressed: () => _showFilterSheet(context),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search characters or categories...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (value) => _onSearchChanged(value, filter),
            ),
          ),
          if (filter.hasActiveFilters)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (filter.states.isNotEmpty)
                    ...filter.states.map(
                      (s) => _ActiveFilterChip(
                        label: s.name.toUpperCase(),
                        onRemove: () {
                          filter.states.remove(s);
                          filter.notifyListeners();
                        },
                      ),
                    ),
                  if (filter.createdRange != null)
                    _ActiveFilterChip(
                      label: 'Date Range',
                      onRemove: () {
                        filter.createdRange = null;
                        filter.notifyListeners();
                      },
                    ),
                  if (filter.sort != CharacterSort.newest)
                    _ActiveFilterChip(
                      label: 'Sorted: ${filter.sort.name}',
                      onRemove: () {
                        filter.sort = CharacterSort.newest;
                        filter.notifyListeners();
                      },
                    ),
                ],
              ),
            ),
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: charRepo.listenable,
              builder: (context, box, _) {
                final filteredCharacters = filter.apply(
                  charRepo.getAll(),
                  catRepo,
                );

                if (filteredCharacters.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const EmptyState(
                          icon: Icons.search_off,
                          message: 'No characters match your filters.',
                        ),
                        if (filter.hasActiveFilters) ...[
                          const SizedBox(height: 16),
                          FilledButton.tonal(
                            onPressed: filter.clear,
                            child: const Text('Clear all filters'),
                          ),
                        ],
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: filteredCharacters.length,
                  itemBuilder: (context, index) {
                    final character = filteredCharacters[index];
                    final category = catRepo.getById(character.categoryId);
                    final categoryName = category?.name ?? 'Unknown';
                    final anotherIsActive =
                        activeId != null && character.id != activeId;

                    return CharacterCard(
                      character: character,
                      categoryName: categoryName,
                      onTap: () => context.push('/character/${character.id}'),
                      onEdit: () =>
                          context.push('/character/${character.id}/edit'),
                      onDelete: () => _deleteCharacter(context, character),
                      onStart: character.state == CharacterState.todo
                          ? () => _startCharacter(context, character)
                          : null,
                      isStartDisabled: anotherIsActive,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/character/new'),
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _startCharacter(
    BuildContext context,
    Character character,
  ) async {
    final confirmed = await showConfirmDialog(
      context: context,
      title: 'Start Working',
      message: 'Start working on ${character.name}?',
      confirmText: 'Start',
    );
    if (!confirmed || !context.mounted) return;

    final error = await context.read<CharacterRepository>().startCharacter(
      character.id,
    );
    if (context.mounted && error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
    }
  }

  Future<void> _deleteCharacter(
    BuildContext context,
    Character character,
  ) async {
    final confirmed = await showConfirmDialog(
      context: context,
      title: 'Delete Character',
      message: 'Are you sure you want to delete "${character.name}"?',
      confirmText: 'Delete',
    );
    if (!confirmed || !context.mounted) return;

    await context.read<CharacterRepository>().delete(character.id);
  }
}

class _ActiveFilterChip extends StatelessWidget {
  final String label;
  final VoidCallback onRemove;

  const _ActiveFilterChip({required this.label, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(label, style: const TextStyle(fontSize: 12)),
      deleteIcon: const Icon(Icons.close, size: 16),
      onDeleted: onRemove,
      backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
    );
  }
}
