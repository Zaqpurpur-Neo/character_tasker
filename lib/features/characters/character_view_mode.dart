import 'package:flutter/foundation.dart';

enum CharacterViewMode { list, grid }

class CharacterViewModeNotifier extends ValueNotifier<CharacterViewMode> {
  CharacterViewModeNotifier() : super(CharacterViewMode.list);

  void toggle() {
    value = value == CharacterViewMode.list
        ? CharacterViewMode.grid
        : CharacterViewMode.list;
  }
}
