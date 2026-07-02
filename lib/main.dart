import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() => runApp(const ShiftTrackerApp());

class ShiftTrackerApp extends StatelessWidget {
  const ShiftTrackerApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF2E7D6B); // clean teal accent

    return MaterialApp(
      title: 'Shift Tracker',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system, // <-- Dark mode: follows the device
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: seed),
        scaffoldBackgroundColor: const Color(0xFFF6F7F9),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: seed,
          brightness: Brightness.dark,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
