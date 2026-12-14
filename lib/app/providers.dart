import 'package:da_art_list/data/repositories/category_repository.dart';
import 'package:da_art_list/data/repositories/category_type_repository.dart';
import 'package:da_art_list/data/repositories/character_repository.dart';
import 'package:da_art_list/data/repositories/settings_repository.dart';

import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

// A centralized list of providers to keep app.dart clean
List<SingleChildWidget> get appProviders => [
  Provider<CategoryTypeRepository>(create: (_) => CategoryTypeRepository()),
  Provider<CategoryRepository>(create: (_) => CategoryRepository()),
  Provider<CharacterRepository>(create: (_) => CharacterRepository()),
  // <-- Added SettingsRepository here
  Provider<SettingsRepository>(create: (_) => SettingsRepository()),
];
