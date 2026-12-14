import 'package:da_art_list/data/repositories/category_repository.dart';
import 'package:da_art_list/data/repositories/character_repository.dart';
import 'package:da_art_list/features/characters/widgets/character_card.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final charRepo = context.watch<CharacterRepository>();
    final catRepo = context.watch<CategoryRepository>();

    return Scaffold(
      appBar: AppBar(title: const Text('Character Tracker')),
      body: ValueListenableBuilder(
        valueListenable: charRepo.listenable,
        builder: (context, box, _) {
          // Get the 5 latest characters (sorted by createdAt descending)
          final allCharacters = charRepo.getAll();
          allCharacters.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          final latestCharacters = allCharacters.take(5).toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // "Not working" card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Icon(
                        Icons.pause_circle_outline,
                        size: 64,
                        color: Theme.of(context).colorScheme.onSurface
                            .withValues(alpha: 0.3),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Not working on anything right now',
                        style: Theme.of(context).textTheme.titleLarge,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Start a timer to track your progress',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface
                              .withValues(alpha: 0.6),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Latest characters header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Latest Characters',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  if (latestCharacters.isNotEmpty)
                    TextButton(
                      onPressed: () => context.go('/characters'),
                      child: const Text('See more'),
                    ),
                ],
              ),
              const SizedBox(height: 8),

              // Latest characters list
              if (latestCharacters.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(32),
                  child: Center(
                    child: Text(
                      'No characters yet',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface
                            .withValues(alpha: 0.5),
                      ),
                    ),
                  ),
                )
              else
                ...latestCharacters.map((character) {
                  final category = catRepo.getById(character.categoryId);
                  final categoryName = category?.name ?? 'Unknown';

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: CharacterCard(
                      character: character,
                      categoryName: categoryName,
                      onTap: () => context.push('/character/${character.id}'),
                    ),
                  );
                }),
            ],
          );
        },
      ),
    );
  }
}
