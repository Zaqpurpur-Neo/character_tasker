import 'package:hive_ce/hive.dart';

import 'models/category_type.dart';
import 'models/category.dart';
import 'models/character.dart';

part 'hive_adapters.g.dart';

// firstTypeId ensures predictable, conflict-free type IDs starting from 0.
@GenerateAdapters([
  AdapterSpec<CategoryType>(),
  AdapterSpec<Category>(),
  AdapterSpec<CharacterState>(),
  AdapterSpec<Character>(),
], firstTypeId: 0)
void _() {}
