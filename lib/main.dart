import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const PGallaryApp());
}

class PGallaryApp extends StatelessWidget {
  const PGallaryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PGallary',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      initialRoute: HomeScreen.routeName,
      routes: {
        HomeScreen.routeName: (_) => const HomeScreen(),
      },
    );
  }
}
