import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const DailyMuhurtaApp());
}

class DailyMuhurtaApp extends StatelessWidget {
  const DailyMuhurtaApp({super.key});

  @override
  Widget build(BuildContext context) {
    const navy = Color(0xFF10183B);
    const green = Color(0xFF19BD91);
    return MaterialApp(
      title: 'Daily Muhurta',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: navy,
        colorScheme: ColorScheme.fromSeed(
          seedColor: green,
          brightness: Brightness.dark,
          surface: const Color(0xFF142D4B),
        ),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
