import 'package:flutter/material.dart';

import '../../data/models/category.dart';

enum CategorySort { newest, oldest, nameAZ }

class CategoryFilter extends ChangeNotifier {
  String searchText = '';
  String? selectedTypeId;
  CategorySort sort = CategorySort.newest;

  bool get hasActiveFilters =>
      searchText.isNotEmpty ||
      selectedTypeId != null ||
      sort != CategorySort.newest;

  void clear() {
    searchText = '';
    selectedTypeId = null;
    sort = CategorySort.newest;
    notifyListeners();
  }

  List<Category> apply(List<Category> all) {
    var result = all.where((c) {
      if (searchText.isNotEmpty &&
          !c.name.toLowerCase().contains(searchText.toLowerCase())) {
        return false;
      }
      if (selectedTypeId != null && c.categoryTypeId != selectedTypeId) {
        return false;
      }
      return true;
    }).toList();

    switch (sort) {
      case CategorySort.newest:
        result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case CategorySort.oldest:
        result.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        break;
      case CategorySort.nameAZ:
        result.sort((a, b) => a.name.compareTo(b.name));
        break;
    }
    return result;
  }
}
