import 'dart:io';

import 'package:da_art_list/data/models/category.dart';
import 'package:da_art_list/data/repositories/category_repository.dart';
import 'package:da_art_list/data/repositories/category_type_repository.dart';
import 'package:da_art_list/shared/widgets/empty_state.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class CategoryListPage extends StatefulWidget {
  const CategoryListPage({super.key});

  @override
  State<CategoryListPage> createState() => _CategoryListPageState();
}

class _CategoryListPageState extends State<CategoryListPage> {
  String _searchQuery = '';
  String? _selectedTypeId;

  @override
  Widget build(BuildContext context) {
    final catRepo = context.watch<CategoryRepository>();
    final typeRepo = context.watch<CategoryTypeRepository>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Categories'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Manage types',
            onPressed: () => context.push('/category-types'),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search field
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search categories...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (value) => setState(() => _searchQuery = value),
            ),
          ),

          // Filter chips
          SizedBox(
            height: 50,
            child: ValueListenableBuilder(
              valueListenable: typeRepo.listenable,
              builder: (context, box, _) {
                final types = typeRepo.getAll();
                return ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: types.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: FilterChip(
                          label: const Text('All'),
                          selected: _selectedTypeId == null,
                          onSelected: (selected) {
                            setState(() => _selectedTypeId = null);
                          },
                        ),
                      );
                    }

                    final type = types[index - 1];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: FilterChip(
                        label: Text(type.name),
                        selected: _selectedTypeId == type.id,
                        onSelected: (selected) {
                          setState(() {
                            _selectedTypeId = selected ? type.id : null;
                          });
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // Category grid
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: catRepo.listenable,
              builder: (context, box, _) {
                var categories = catRepo.getAll();

                // Apply search filter
                if (_searchQuery.isNotEmpty) {
                  categories = categories
                      .where(
                        (c) => c.name.toLowerCase().contains(
                          _searchQuery.toLowerCase(),
                        ),
                      )
                      .toList();
                }

                // Apply type filter
                if (_selectedTypeId != null) {
                  categories = categories
                      .where((c) => c.categoryTypeId == _selectedTypeId)
                      .toList();
                }

                if (categories.isEmpty) {
                  return const EmptyState(
                    icon: Icons.folder_outlined,
                    message: 'No categories found.',
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                  ),
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    return _CategoryCard(category: category);
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/category/new'),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final Category category;

  const _CategoryCard({required this.category});

  @override
  Widget build(BuildContext context) {
    final typeRepo = context.watch<CategoryTypeRepository>();
    final type = typeRepo.getById(category.categoryTypeId);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/category/${category.id}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Icon preview
            Expanded(
              child: Container(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                child: category.imagePath != null
                    ? Image.file(File(category.imagePath!), fit: BoxFit.cover)
                    : Icon(
                        Icons.folder,
                        size: 48,
                        color: Theme.of(context).colorScheme.onSurface
                            .withValues(alpha: 0.3),
                      ),
              ),
            ),
            // Name and type
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category.name,
                    style: Theme.of(context).textTheme.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (type != null)
                    Text(
                      type.name,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface
                            .withValues(alpha: 0.6),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
