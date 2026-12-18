import 'package:da_art_list/data/models/character.dart';
import 'package:da_art_list/data/repositories/category_repository.dart';
import 'package:da_art_list/data/repositories/category_type_repository.dart';
import 'package:da_art_list/features/characters/character_filter.dart';
import 'package:da_art_list/shared/widgets/buttons.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:da_art_list/app/theme.dart';

class CharacterFilterSheet extends StatefulWidget {
  final CharacterFilter filter;

  const CharacterFilterSheet({super.key, required this.filter});

  @override
  State<CharacterFilterSheet> createState() => _CharacterFilterSheetState();
}

class _CharacterFilterSheetState extends State<CharacterFilterSheet> {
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

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
        border: Border(top: BorderSide(color: AppColors.outlineSoft, width: 1)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'FILTERS',
                  style: TextStyle(
                    fontFamily: 'JetBrainsMono',
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textDim,
                    letterSpacing: 0.8,
                  ),
                ),
                TextButton(onPressed: _clear, child: const Text('Clear all')),
              ],
            ),
          ),
          const Divider(color: AppColors.outlineSoft, height: 1),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'STATE',
                    style: TextStyle(
                      fontFamily: 'JetBrainsMono',
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textDim,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: CharacterState.values.map((state) {
                      return _FilterChip(
                        label: state.name.toUpperCase(),
                        selected: _tempStates.contains(state),
                        onTap: () {
                          setState(() {
                            if (_tempStates.contains(state)) {
                              _tempStates.remove(state);
                            } else {
                              _tempStates.add(state);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'CATEGORY TYPE',
                    style: TextStyle(
                      fontFamily: 'JetBrainsMono',
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textDim,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: types.map((type) {
                      return _FilterChip(
                        label: type.name,
                        selected: _tempCategoryTypeIds.contains(type.id),
                        onTap: () {
                          setState(() {
                            if (_tempCategoryTypeIds.contains(type.id)) {
                              _tempCategoryTypeIds.remove(type.id);
                            } else {
                              _tempCategoryTypeIds.add(type.id);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'CATEGORY',
                    style: TextStyle(
                      fontFamily: 'JetBrainsMono',
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textDim,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: categories.map((cat) {
                      return _FilterChip(
                        label: cat.name,
                        selected: _tempCategoryIds.contains(cat.id),
                        onTap: () {
                          setState(() {
                            if (_tempCategoryIds.contains(cat.id)) {
                              _tempCategoryIds.remove(cat.id);
                            } else {
                              _tempCategoryIds.add(cat.id);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'CREATED DATE',
                    style: TextStyle(
                      fontFamily: 'JetBrainsMono',
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textDim,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: _pickDateRange,
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      height: 40,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: AppColors.outlineSoft,
                          width: 1,
                        ),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_outlined,
                            size: 16,
                            color: AppColors.textDim,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _tempCreatedRange == null
                                ? 'Any date'
                                : '${_tempCreatedRange!.start.day}/${_tempCreatedRange!.start.month}/${_tempCreatedRange!.start.year} - ${_tempCreatedRange!.end.day}/${_tempCreatedRange!.end.month}/${_tempCreatedRange!.end.year}',
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 14,
                              color: AppColors.text,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'SORT BY',
                    style: TextStyle(
                      fontFamily: 'JetBrainsMono',
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textDim,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 40,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: AppColors.outlineSoft,
                        width: 1,
                      ),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<CharacterSort>(
                        value: _tempSort,
                        isExpanded: true,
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
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
          const Divider(color: AppColors.outlineSoft, height: 1),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: SecondaryButton(
                    onPressed: () => Navigator.of(context).pop(),
                    label: 'Cancel',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: PrimaryButton(onPressed: _apply, label: 'Apply'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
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
