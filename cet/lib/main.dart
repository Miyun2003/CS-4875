import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:cet/screens/main_navigation.dart';

void main() async {
  // 1. Ensure Flutter bindings are initialized
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Initialize Hive for Flutter
  await Hive.initFlutter();

  // 3. Open a box to store our scanned items globally
  await Hive.openBox('itemsBox');

  runApp(const FreshGuardApp());
}

class FreshGuardApp extends StatelessWidget {
  const FreshGuardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Consumer Expiration Tracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.green,
        scaffoldBackgroundColor: Colors.white,
      ),
      home: const MainNavigation(),
    );
  }
}