
import 'package:flutter/material.dart';
import 'theme/app_theme.dart';

class StricklyApp extends StatelessWidget {
  const StricklyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Strickly',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const Scaffold(
        body: Center(
          child: Text(
            'Welcome to Strickly',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Color(0xFF49365F),
            ),
          ),
        ),
      ),
    );
  }
}
