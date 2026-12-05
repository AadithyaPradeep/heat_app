import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const HeatSafetyApp());
}

class HeatSafetyApp extends StatelessWidget {
  const HeatSafetyApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF176B87);
    return MaterialApp(
      title: 'Heat Safety',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: seed),
        scaffoldBackgroundColor: const Color(0xFFF4F8FA),
      ),
      home: const HomeScreen(),
    );
  }
}
