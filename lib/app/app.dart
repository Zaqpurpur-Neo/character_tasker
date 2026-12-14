import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'router.dart';
import 'theme.dart';
import 'providers.dart'; // <-- ADD THIS IMPORT

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    // <-- WRAP MaterialApp.router WITH MultiProvider
    return MultiProvider(
      providers: appProviders,
      child: MaterialApp.router(
        title: 'Character Tracker',
        theme: AppTheme.dark,
        routerConfig: appRouter,
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
