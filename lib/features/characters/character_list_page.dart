import 'package:da_art_list/data/models/character.dart';
import 'package:da_art_list/data/repositories/category_repository.dart';
import 'package:da_art_list/data/repositories/character_repository.dart';
import 'package:da_art_list/features/characters/widgets/character_card.dart';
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
  String _searchQuery = '';
  String? _selectedCategoryId;
  CharacterState? _selectedState;

  @override
  Widget build(BuildContext context) {
    final charRepo = context.watch<CharacterRepository>();
    final catRepo = context.watch<CategoryRepository>();

    return Scaffold(
      appBar: AppBar(title: const Text('Characters')),
      body: Column(
        children: [
          // Search field
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search characters...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (value) => setState(() => _searchQuery = value),
            ),
          ),

          // Category filter chips
          SizedBox(
            height: 50,
            child: ValueListenableBuilder(
              valueListenable: catRepo.listenable,
              builder: (context, box, _) {
                final categories = catRepo.getAll();
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      FilterChip(
                        label: const Text('All Categories'),
                        selected: _selectedCategoryId == null,
                        onSelected: (selected) {
                          setState(() => _selectedCategoryId = null);
                        },
                      ),
                      const SizedBox(width: 8),
                      ...categories.map((category) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(category.name),
                            selected: _selectedCategoryId == category.id,
                            onSelected: (selected) {
                              setState(() {
                                _selectedCategoryId = selected
                                    ? category.id
                                    : null;
                              });
                            },
                          ),
                        );
                      }).toList(),
                    ],
                  ),
                );
              },
            ),
          ),

          // State filter chips
          // State filter chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('All States'),
                  selected: _selectedState == null,
                  onSelected: (selected) {
                    setState(() => _selectedState = null);
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Todo'),
                  selected: _selectedState == CharacterState.todo,
                  onSelected: (selected) {
                    setState(() {
                      _selectedState = selected ? CharacterState.todo : null;
                    });
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('In Progress'),
                  selected: _selectedState == CharacterState.progress,
                  onSelected: (selected) {
                    setState(() {
                      _selectedState = selected
                          ? CharacterState.progress
                          : null;
                    });
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Done'),
                  selected: _selectedState == CharacterState.done,
                  onSelected: (selected) {
                    setState(() {
                      _selectedState = selected ? CharacterState.done : null;
                    });
                  },
                ),
              ],
            ),
          ),

          // Character list
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: charRepo.listenable,
              builder: (context, box, _) {
                var characters = charRepo.getAll();

                // Apply search filter
                if (_searchQuery.isNotEmpty) {
                  characters = characters
                      .where(
                        (c) => c.name.toLowerCase().contains(
                          _searchQuery.toLowerCase(),
                        ),
                      )
                      .toList();
                }

                // Apply category filter
                if (_selectedCategoryId != null) {
                  characters = characters
                      .where((c) => c.categoryId == _selectedCategoryId)
                      .toList();
                }

                // Apply state filter
                if (_selectedState != null) {
                  characters = characters
                      .where((c) => c.state == _selectedState)
                      .toList();
                }

                if (characters.isEmpty) {
                  return const EmptyState(
                    icon: Icons.people_outline,
                    message: 'No characters found.',
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: characters.length,
                  itemBuilder: (context, index) {
                    final character = characters[index];
                    final category = catRepo.getById(character.categoryId);
                    final categoryName = category?.name ?? 'Unknown';

                    return CharacterCard(
                      character: character,
                      categoryName: categoryName,
                      onTap: () => context.push('/character/${character.id}'),
                      onEdit: () =>
                          context.push('/character/${character.id}/edit'),
                      onDelete: () => _deleteCharacter(context, character),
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

    if (!confirmed) return;

    final repo = context.read<CharacterRepository>();
    await repo.delete(character.id);
    if (!context.mounted) return;
  }
}
