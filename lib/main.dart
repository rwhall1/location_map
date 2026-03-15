// ─────────────────────────────────────────────────────────────────────────────
//  main.dart  –  Entry point
//
//  Sets up:
//    • ProviderScope  (Riverpod)
//    • MaterialApp with a dark / light theme
//    • Routes: MapScreen (home), SettingsScreen
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'screens/map_screen.dart';
import 'screens/settings_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    // ProviderScope is required at the root for Riverpod
    const ProviderScope(child: LocationMapApp()),
  );
}

class LocationMapApp extends StatelessWidget {
  const LocationMapApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My Location Map',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,

      // ── Force US English regardless of device locale ──────────────────
      locale: const Locale('en', 'US'),
      supportedLocales: const [
        Locale('en', 'US'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      // ── Light theme ──────────────────────────────────────────────────
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1A73E8),
          brightness: Brightness.light,
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 2,
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          shape: CircleBorder(),
        ),
      ),

      // ── Dark theme ───────────────────────────────────────────────────
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1A73E8),
          brightness: Brightness.dark,
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 2,
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          shape: CircleBorder(),
        ),
      ),

      // ── Routes ───────────────────────────────────────────────────────
      initialRoute: '/',
      routes: {
        '/':         (_) => const MapScreen(),
        '/settings': (_) => const SettingsScreen(),
      },
    );
  }
}

