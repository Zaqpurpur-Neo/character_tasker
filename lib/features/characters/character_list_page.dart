import 'dart:async';

import 'package:da_art_list/app/theme.dart';
import 'package:da_art_list/data/models/character.dart';
import 'package:da_art_list/data/repositories/category_repository.dart';
import 'package:da_art_list/data/repositories/character_repository.dart';
import 'package:da_art_list/data/repositories/settings_repository.dart';
import 'package:da_art_list/features/characters/character_filter.dart';
import 'package:da_art_list/features/characters/character_view_mode.dart';
import 'package:da_art_list/features/characters/widgets/character_card.dart';
import 'package:da_art_list/features/characters/widgets/character_filter_sheet.dart';
import 'package:da_art_list/shared/widgets/app_avatar.dart';
import 'package:da_art_list/shared/widgets/app_list_row.dart';
import 'package:da_art_list/shared/widgets/confirm_dialog.dart';
import 'package:da_art_list/shared/widgets/empty_state.dart';
import 'package:da_art_list/shared/widgets/status_badge.dart';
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
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      builder: (context) => CharacterFilterSheet(filter: filter),
    );
  }

  void _showMenu(BuildContext context, Character character) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (character.state == CharacterState.todo)
              ListTile(
                leading: const Icon(Icons.play_arrow_outlined, size: 20),
                title: const Text('Start'),
                enabled: !context
                    .read<SettingsRepository>()
                    .activeCharacterId
                    .toString()
                    .contains(character.id),
                onTap: () {
                  Navigator.pop(context);
                  _startCharacter(context, character);
                },
              ),
            ListTile(
              leading: const Icon(Icons.edit_outlined, size: 20),
              title: const Text('Edit'),
              onTap: () {
                Navigator.pop(context);
                context.push('/character/${character.id}/edit');
              },
            ),
            ListTile(
              leading: Icon(
                Icons.delete_outlined,
                size: 20,
                color: Theme.of(context).colorScheme.error,
              ),
              title: Text(
                'Delete',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              onTap: () {
                Navigator.pop(context);
                _deleteCharacter(context, character);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final charRepo = context.watch<CharacterRepository>();
    final catRepo = context.watch<CategoryRepository>();
    final settingsRepo = context.watch<SettingsRepository>();
    final filter = context.watch<CharacterFilter>();
    final viewMode = context.watch<CharacterViewModeNotifier>();
    final activeId = settingsRepo.activeCharacterId;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Characters'),
        actions: [
          IconButton(
            icon: Icon(
              viewMode.value == CharacterViewMode.list
                  ? Icons.grid_view_outlined
                  : Icons.list_outlined,
              size: 20,
            ),
            onPressed: () => viewMode.toggle(),
          ),
          IconButton(
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.filter_alt_outlined, size: 20),
                if (filter.hasActiveFilters)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: AppColors.mint,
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
            child: SizedBox(
              height: 40,
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search...',
                  prefixIcon: const Icon(Icons.search_outlined, size: 20),
                ),
                onChanged: (value) => _onSearchChanged(value, filter),
              ),
            ),
          ),
          if (filter.hasActiveFilters)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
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
                      label: 'DATE RANGE',
                      onRemove: () {
                        filter.createdRange = null;
                        filter.notifyListeners();
                      },
                    ),
                  if (filter.sort != CharacterSort.newest)
                    _ActiveFilterChip(
                      label: 'SORTED',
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
                  return EmptyState(
                    icon: Icons.search_off_outlined,
                    title: 'No characters found',
                    subtitle: filter.hasActiveFilters
                        ? 'Try adjusting your filters'
                        : 'Create your first character',
                    actionLabel: filter.hasActiveFilters
                        ? 'Clear filters'
                        : null,
                    onAction: filter.hasActiveFilters ? filter.clear : null,
                  );
                }

                if (viewMode.value == CharacterViewMode.grid) {
                  return GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.58,
                        ),
                    itemCount: filteredCharacters.length,
                    itemBuilder: (context, index) {
                      final character = filteredCharacters[index];
                      final category = catRepo.getById(character.categoryId);
                      final categoryName = category?.name ?? 'Unknown';

                      return CharacterCard(
                        character: character,
                        categoryName: categoryName,
                        onTap: () => context.push('/character/${character.id}'),
                      );
                    },
                  );
                } else {
                  return ListView.builder(
                    padding: EdgeInsets.zero,
                    itemCount: filteredCharacters.length,
                    itemBuilder: (context, index) {
                      final character = filteredCharacters[index];
                      final category = catRepo.getById(character.categoryId);
                      final categoryName = category?.name ?? 'Unknown';

                      return AppListRow(
                        leading: AppAvatar(
                          imagePath: character.imagePath,
                          size: 48,
                        ),
                        title: character.name,
                        subtitle: categoryName.toUpperCase(),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            StatusBadge(state: character.state),
                            const SizedBox(width: 8),
                            IconButton(
                              icon: const Icon(
                                Icons.more_vert_outlined,
                                size: 20,
                              ),
                              onPressed: () => _showMenu(context, character),
                            ),
                          ],
                        ),
                        onTap: () => context.push('/character/${character.id}'),
                      );
                    },
                  );
                }
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/character/new'),
        backgroundColor: AppColors.mint,
        foregroundColor: AppColors.background,
        elevation: 0,
        child: const Icon(Icons.add_outlined, size: 20),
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
      isDestructive: true,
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
    return Container(
      height: 28,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.mintContainer,
        border: Border.all(color: AppColors.mint, width: 1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'JetBrainsMono',
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: AppColors.mint,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(width: 4),
          InkWell(
            onTap: onRemove,
            child: const Icon(Icons.close, size: 14, color: AppColors.mint),
          ),
        ],
      ),
    );
  }
}
