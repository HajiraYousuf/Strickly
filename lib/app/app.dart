
import 'package:flutter/material.dart';

import '../features/home/home_screen.dart';
import 'theme/app_theme.dart';

class StricklyApp extends StatefulWidget {
  const StricklyApp({super.key});

  @override
  State<StricklyApp> createState() => _StricklyAppState();
}

class _StricklyAppState extends State<StricklyApp> {
  ThemeMode themeMode = ThemeMode.light;

  void toggleTheme() {
    setState(() {
      themeMode = themeMode == ThemeMode.light
          ? ThemeMode.dark
          : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Strickly',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      home: HomeScreen(
        onToggleTheme: toggleTheme,
      ),
    );
  }
}
