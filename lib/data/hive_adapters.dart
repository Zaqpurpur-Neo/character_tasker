import 'package:da_art_list/data/models/category.dart';
import 'package:da_art_list/data/models/category_type.dart';
import 'package:da_art_list/data/models/character.dart';
import 'package:da_art_list/data/models/history_event.dart';
import 'package:hive_ce/hive.dart';

part 'hive_adapters.g.dart';

// firstTypeId ensures predictable, conflict-free type IDs starting from 0.
@GenerateAdapters([
  AdapterSpec<CategoryType>(),
  AdapterSpec<Category>(),
  AdapterSpec<CharacterState>(),
  AdapterSpec<Character>(),
  AdapterSpec<HistoryType>(),
  AdapterSpec<TargetKind>(),
  AdapterSpec<HistoryEvent>(),
], firstTypeId: 0)
void _() {}
