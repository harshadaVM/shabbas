import 'package:flutter/material.dart';

import 'theme/shabbas_theme.dart';
import 'ui/screens/splash_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Shabbas',
      theme: ShabbasTheme.light,
      home: const SplashScreen(),
    );
  }
}
