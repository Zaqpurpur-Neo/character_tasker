import 'package:da_art_list/data/repositories/category_repository.dart';
import 'package:da_art_list/data/repositories/category_type_repository.dart';
import 'package:da_art_list/data/repositories/character_repository.dart';
import 'package:da_art_list/data/repositories/history_repository.dart';
import 'package:da_art_list/data/repositories/settings_repository.dart';
import 'package:da_art_list/features/categories/category_filter.dart';
import 'package:da_art_list/features/characters/character_filter.dart';
import 'package:da_art_list/features/characters/character_view_mode.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

List<SingleChildWidget> get appProviders => [
  Provider<HistoryRepository>(create: (_) => HistoryRepository()),
  Provider<CategoryTypeRepository>(
    create: (context) =>
        CategoryTypeRepository(context.read<HistoryRepository>()),
  ),
  Provider<CategoryRepository>(
    create: (context) => CategoryRepository(context.read<HistoryRepository>()),
  ),
  Provider<CharacterRepository>(
    create: (context) => CharacterRepository(context.read<HistoryRepository>()),
  ),
  Provider<SettingsRepository>(create: (_) => SettingsRepository()),
  ChangeNotifierProvider<CharacterFilter>(create: (_) => CharacterFilter()),
  ChangeNotifierProvider<CategoryFilter>(create: (_) => CategoryFilter()),
  ChangeNotifierProvider<CharacterViewModeNotifier>(
    create: (_) => CharacterViewModeNotifier(),
  ),
];
