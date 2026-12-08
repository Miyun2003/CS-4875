
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:cet/screens/main_navigation.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await Hive.initFlutter();

  // Store scanned food items
  await Hive.openBox('itemsBox');

  // Store user settings
  await Hive.openBox('settingsBox');

  runApp(const FreshGuardApp());
}

class FreshGuardApp extends StatelessWidget {
  const FreshGuardApp({super.key});

  // Create application-wide theme
  ThemeData _buildTheme(Brightness brightness) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: Colors.green,
      brightness: brightness,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,

      // Screen backgrounds
      scaffoldBackgroundColor: colorScheme.surface,

      // App bars
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        centerTitle: true,
      ),

      // Bottom navigation bar
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: colorScheme.surface,
        selectedItemColor: colorScheme.primary,
        unselectedItemColor: colorScheme.onSurfaceVariant,
        type: BottomNavigationBarType.fixed,
      ),

      // Material 3 navigation bar
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colorScheme.surface,
        indicatorColor: colorScheme.secondaryContainer,
      ),

      // Cards
      cardTheme: CardThemeData(
        color: colorScheme.surfaceContainerLow,
      ),

      // Dialogs
      dialogTheme: DialogThemeData(
        backgroundColor: colorScheme.surfaceContainerHigh,
      ),

      // Icons
      iconTheme: IconThemeData(
        color: colorScheme.onSurface,
      ),

      // Dividers
      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant,
      ),

      // Input fields
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerLow,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),

      // Floating action buttons
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorScheme.primaryContainer,
        foregroundColor: colorScheme.onPrimaryContainer,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Box>(
      valueListenable: Hive.box('settingsBox').listenable(),

      builder: (context, box, child) {
        // Default appearance is Light mode
        final appearance = box.get(
          'appearance',
          defaultValue: 'Light',
        );

        ThemeMode themeMode = ThemeMode.light;

        // Apply the user's selected appearance
        if (appearance == 'Light') {
          themeMode = ThemeMode.light;
        } else if (appearance == 'Dark') {
          themeMode = ThemeMode.dark;
        } else if (appearance == 'System') {
          themeMode = ThemeMode.system;
        }

        return MaterialApp(
          title: 'Consumer Expiration Tracker',
          debugShowCheckedModeBanner: false,

          // Light Mode
          theme: _buildTheme(Brightness.light),

          // Dark Mode
          darkTheme: _buildTheme(Brightness.dark),

          // Apply selected appearance to the entire app
          themeMode: themeMode,

          home: const MainNavigation(),
        );
      },
    );
  }
}
