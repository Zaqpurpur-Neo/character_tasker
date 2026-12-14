import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/repositories/category_repository.dart';
import '../../data/repositories/category_type_repository.dart';
import '../../data/models/category.dart';
import '../../shared/widgets/empty_state.dart';
import 'category_filter.dart';

class CategoryListPage extends StatefulWidget {
  const CategoryListPage({super.key});

  @override
  State<CategoryListPage> createState() => _CategoryListPageState();
}

class _CategoryListPageState extends State<CategoryListPage> {
  @override
  Widget build(BuildContext context) {
    final catRepo = context.watch<CategoryRepository>();
    final typeRepo = context.watch<CategoryTypeRepository>();
    final filter = context.watch<CategoryFilter>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Categories'),
        actions: [
          PopupMenuButton<CategorySort>(
            icon: const Icon(Icons.sort),
            tooltip: 'Sort',
            initialValue: filter.sort,
            onSelected: (sort) {
              filter.sort = sort;
              filter.notifyListeners();
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: CategorySort.newest,
                child: Text('Newest First'),
              ),
              PopupMenuItem(
                value: CategorySort.oldest,
                child: Text('Oldest First'),
              ),
              PopupMenuItem(
                value: CategorySort.nameAZ,
                child: Text('Name (A-Z)'),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Manage types',
            onPressed: () => context.push('/category-types'),
          ),
        ],
      ),
      body: Column(
        children: [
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
              onChanged: (value) {
                filter.searchText = value;
                filter.notifyListeners();
              },
            ),
          ),
          SizedBox(
            height: 50,
            child: ValueListenableBuilder(
              valueListenable: typeRepo.listenable,
              builder: (context, box, _) {
                final types = typeRepo.getAll();
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      FilterChip(
                        label: const Text('All'),
                        selected: filter.selectedTypeId == null,
                        onSelected: (selected) {
                          filter.selectedTypeId = null;
                          filter.notifyListeners();
                        },
                      ),
                      const SizedBox(width: 8),
                      ...types.map((type) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(type.name),
                            selected: filter.selectedTypeId == type.id,
                            onSelected: (selected) {
                              filter.selectedTypeId = selected ? type.id : null;
                              filter.notifyListeners();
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
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: catRepo.listenable,
              builder: (context, box, _) {
                final categories = filter.apply(catRepo.getAll());

                if (categories.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const EmptyState(
                          icon: Icons.folder_outlined,
                          message: 'No categories found.',
                        ),
                        if (filter.hasActiveFilters) ...[
                          const SizedBox(height: 16),
                          FilledButton.tonal(
                            onPressed: filter.clear,
                            child: const Text('Clear filters'),
                          ),
                        ],
                      ],
                    ),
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
