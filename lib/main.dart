import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
// import 'package:firebase_core/firebase_core.dart';   // uncomment after flutterfire configure

import 'state/app_state.dart';
import 'services/notification_service.dart';
import 'screens/home_screen.dart';
import 'screens/calendar_screen.dart';
import 'screens/stats_screen.dart';
import 'screens/settings_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Version 3 – notifications. Safe to keep; no-op until user enables reminders.
  await NotificationService.init();

  // Version 3 – Firebase cloud backup. Uncomment AFTER running flutterfire configure:
  // await Firebase.initializeApp();

  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState()..init(),
      child: const ShiftTrackerApp(),
    ),
  );
}

class ShiftTrackerApp extends StatelessWidget {
  const ShiftTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF2E7D6B); // clean teal accent
    final themeMode = context.select<AppState, ThemeMode>(
        (s) => s.settings.themeMode);

    return MaterialApp(
      title: 'Shift Tracker',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode, // V3 dark mode (system/light/dark toggle in Settings)
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: seed),
        scaffoldBackgroundColor: const Color(0xFFF6F7F9),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme:
            ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.dark),
      ),
      home: const RootNav(),
    );
  }
}

/// Bottom-tab shell: Shifts · Calendar · Stats · Settings.
class RootNav extends StatefulWidget {
  const RootNav({super.key});

  @override
  State<RootNav> createState() => _RootNavState();
}

class _RootNavState extends State<RootNav> {
  int _index = 0;

  final _pages = const [
    HomeScreen(),
    CalendarScreen(),
    StatsScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.list_alt), label: 'Shifts'),
          NavigationDestination(
              icon: Icon(Icons.calendar_month), label: 'Calendar'),
          NavigationDestination(
              icon: Icon(Icons.bar_chart), label: 'Stats'),
          NavigationDestination(
              icon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }
}
