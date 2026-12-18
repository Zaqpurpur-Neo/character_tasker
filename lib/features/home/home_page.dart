import 'package:da_art_list/data/repositories/category_repository.dart';
import 'package:da_art_list/data/repositories/character_repository.dart';
import 'package:da_art_list/features/home/widgets/current_work_card.dart';
import 'package:da_art_list/shared/widgets/app_avatar.dart';
import 'package:da_art_list/shared/widgets/app_list_row.dart';
import 'package:da_art_list/shared/widgets/section_label.dart';
import 'package:da_art_list/shared/widgets/status_badge.dart';
import 'package:da_art_list/app/theme.dart';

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
      appBar: AppBar(title: const Text('Home')),
      body: ValueListenableBuilder(
        valueListenable: charRepo.listenable,
        builder: (context, box, _) {
          final allCharacters = charRepo.getAll();
          allCharacters.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          final latestCharacters = allCharacters.take(5).toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const SectionLabel(text: 'NOW'),
              const CurrentWorkCard(),
              const SizedBox(height: 24),
              SectionLabel(
                text: 'LATEST',
                trailing: latestCharacters.isNotEmpty
                    ? TextButton(
                        onPressed: () => context.go('/characters'),
                        child: const Text('See more'),
                      )
                    : null,
              ),
              if (latestCharacters.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(
                    child: Text(
                      'No characters yet',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13,
                        color: AppColors.textDim,
                      ),
                    ),
                  ),
                )
              else
                ...latestCharacters.map((character) {
                  final category = catRepo.getById(character.categoryId);
                  final categoryName = category?.name ?? 'Unknown';

                  return AppListRow(
                    leading: AppAvatar(
                      imagePath: character.imagePath,
                      size: 48,
                    ),
                    title: character.name,
                    subtitle: categoryName,
                    trailing: StatusBadge(state: character.state),
                    onTap: () => context.push('/character/${character.id}'),
                  );
                }),
            ],
          );
        },
      ),
    );
  }
}
