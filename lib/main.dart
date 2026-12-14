import 'package:da_art_list/app/app.dart';
import 'package:da_art_list/app/theme.dart';
import 'package:da_art_list/data/hive_setup.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  // TODO (later, when the models and adapters exist):

  await initHive();
  // Hive.registerAdapters();
  // await Hive.openBox<CategoryType>('category_types');
  // await Hive.openBox<Category>('categories');
  // await Hive.openBox<Character>('characters');
  // await Hive.openBox('settings');
  // await seedDefaultTypes();

  runApp(const App());
}
