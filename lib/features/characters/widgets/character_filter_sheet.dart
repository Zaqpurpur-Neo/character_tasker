import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/repositories/category_repository.dart';
import '../../../data/repositories/category_type_repository.dart';
import '../../../data/models/character.dart';
import '../character_filter.dart';

class CharacterFilterSheet extends StatefulWidget {
  final CharacterFilter filter;

  const CharacterFilterSheet({super.key, required this.filter});

  @override
  State<CharacterFilterSheet> createState() => _CharacterFilterSheetState();
}

class _CharacterFilterSheetState extends State<CharacterFilterSheet> {
  // Temporary state to allow "Apply" / "Cancel" behavior
  late String _tempSearch;
  late Set<String> _tempCategoryIds;
  late Set<String> _tempCategoryTypeIds;
  late Set<CharacterState> _tempStates;
  late DateTimeRange? _tempCreatedRange;
  late CharacterSort _tempSort;

  @override
  void initState() {
    super.initState();
    _tempSearch = widget.filter.searchText;
    _tempCategoryIds = {...widget.filter.categoryIds};
    _tempCategoryTypeIds = {...widget.filter.categoryTypeIds};
    _tempStates = {...widget.filter.states};
    _tempCreatedRange = widget.filter.createdRange;
    _tempSort = widget.filter.sort;
  }

  void _apply() {
    widget.filter.searchText = _tempSearch;
    widget.filter.categoryIds = _tempCategoryIds;
    widget.filter.categoryTypeIds = _tempCategoryTypeIds;
    widget.filter.states = _tempStates;
    widget.filter.createdRange = _tempCreatedRange;
    widget.filter.sort = _tempSort;
    widget.filter.notifyListeners();
    Navigator.of(context).pop();
  }

  void _clear() {
    setState(() {
      _tempSearch = '';
      _tempCategoryIds.clear();
      _tempCategoryTypeIds.clear();
      _tempStates.clear();
      _tempCreatedRange = null;
      _tempSort = CharacterSort.newest;
    });
  }

  Future<void> _pickDateRange() async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDateRange: _tempCreatedRange,
    );
    if (range != null) {
      setState(() => _tempCreatedRange = range);
    }
  }

  @override
  Widget build(BuildContext context) {
    final catRepo = context.watch<CategoryRepository>();
    final typeRepo = context.watch<CategoryTypeRepository>();
    final categories = catRepo.getAll();
    final types = typeRepo.getAll();

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 16,
        right: 16,
        top: 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Filters', style: Theme.of(context).textTheme.titleLarge),
              TextButton(onPressed: _clear, child: const Text('Clear all')),
            ],
          ),
          const Divider(),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SectionTitle(title: 'State'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: CharacterState.values.map((state) {
                      return FilterChip(
                        label: Text(state.name.toUpperCase()),
                        selected: _tempStates.contains(state),
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              _tempStates.add(state);
                            } else {
                              _tempStates.remove(state);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  _SectionTitle(title: 'Category Type'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: types.map((type) {
                      return FilterChip(
                        label: Text(type.name),
                        selected: _tempCategoryTypeIds.contains(type.id),
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              _tempCategoryTypeIds.add(type.id);
                            } else {
                              _tempCategoryTypeIds.remove(type.id);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  _SectionTitle(title: 'Category'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: categories.map((cat) {
                      return FilterChip(
                        label: Text(cat.name),
                        selected: _tempCategoryIds.contains(cat.id),
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              _tempCategoryIds.add(cat.id);
                            } else {
                              _tempCategoryIds.remove(cat.id);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  _SectionTitle(title: 'Created Date'),
                  InkWell(
                    onTap: _pickDateRange,
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: Theme.of(context).colorScheme.outline,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today, size: 20),
                          const SizedBox(width: 12),
                          Text(
                            _tempCreatedRange == null
                                ? 'Any date'
                                : '${_tempCreatedRange!.start.day}/${_tempCreatedRange!.start.month}/${_tempCreatedRange!.start.year} - ${_tempCreatedRange!.end.day}/${_tempCreatedRange!.end.month}/${_tempCreatedRange!.end.year}',
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _SectionTitle(title: 'Sort By'),
                  DropdownButtonFormField<CharacterSort>(
                    value: _tempSort,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: CharacterSort.newest,
                        child: Text('Newest First'),
                      ),
                      DropdownMenuItem(
                        value: CharacterSort.oldest,
                        child: Text('Oldest First'),
                      ),
                      DropdownMenuItem(
                        value: CharacterSort.nameAZ,
                        child: Text('Name (A-Z)'),
                      ),
                      DropdownMenuItem(
                        value: CharacterSort.nameZA,
                        child: Text('Name (Z-A)'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => _tempSort = value);
                    },
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: FilledButton(
                    onPressed: _apply,
                    child: const Text('Apply'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}
