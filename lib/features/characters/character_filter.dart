import 'package:da_art_list/data/models/character.dart';
import 'package:da_art_list/data/repositories/category_repository.dart';
import 'package:flutter/material.dart';

enum CharacterSort { newest, oldest, nameAZ, nameZA }

class CharacterFilter extends ChangeNotifier {
  String searchText = '';
  Set<String> categoryIds = {};
  Set<String> categoryTypeIds = {};
  Set<CharacterState> states = {};
  DateTimeRange? createdRange;
  CharacterSort sort = CharacterSort.newest;

  bool get hasActiveFilters =>
      searchText.isNotEmpty ||
      categoryIds.isNotEmpty ||
      categoryTypeIds.isNotEmpty ||
      states.isNotEmpty ||
      createdRange != null ||
      sort != CharacterSort.newest;

  void clear() {
    searchText = '';
    categoryIds.clear();
    categoryTypeIds.clear();
    states.clear();
    createdRange = null;
    sort = CharacterSort.newest;
    notifyListeners();
  }

  List<Character> apply(List<Character> all, CategoryRepository catRepo) {
    var result = all.where((c) {
      // 1. Search filter (case-insensitive, matches character name or category name)
      if (searchText.isNotEmpty) {
        final cat = catRepo.getById(c.categoryId);
        final catName = cat?.name.toLowerCase() ?? '';
        final lowerSearch = searchText.toLowerCase();
        if (!c.name.toLowerCase().contains(lowerSearch) &&
            !catName.contains(lowerSearch)) {
          return false;
        }
      }

      // 2. Category filter
      if (categoryIds.isNotEmpty && !categoryIds.contains(c.categoryId)) {
        return false;
      }

      // 3. Category Type filter
      if (categoryTypeIds.isNotEmpty) {
        final cat = catRepo.getById(c.categoryId);
        if (cat == null || !categoryTypeIds.contains(cat.categoryTypeId)) {
          return false;
        }
      }

      // 4. State filter
      if (states.isNotEmpty && !states.contains(c.state)) {
        return false;
      }

      // 5. Date range filter
      if (createdRange != null) {
        final date = c.createdAt;
        // Normalize to start/end of day for accurate comparison
        final start = DateTime(
          createdRange!.start.year,
          createdRange!.start.month,
          createdRange!.start.day,
        );
        final end = DateTime(
          createdRange!.end.year,
          createdRange!.end.month,
          createdRange!.end.day,
          23,
          59,
          59,
        );
        if (date.isBefore(start) || date.isAfter(end)) {
          return false;
        }
      }

      return true;
    }).toList();

    // 6. Sorting
    switch (sort) {
      case CharacterSort.newest:
        result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case CharacterSort.oldest:
        result.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        break;
      case CharacterSort.nameAZ:
        result.sort((a, b) => a.name.compareTo(b.name));
        break;
      case CharacterSort.nameZA:
        result.sort((a, b) => b.name.compareTo(a.name));
        break;
    }

    return result;
  }
}
