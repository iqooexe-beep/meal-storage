import 'package:flutter/material.dart';
import 'screens/home_shell.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MealStorageApp());
}

class MealStorageApp extends StatefulWidget {
  const MealStorageApp({super.key});
  @override
  State<MealStorageApp> createState() => MealStorageAppState();
}

class MealStorageAppState extends State<MealStorageApp> {
  bool dark = false;
  void toggleTheme(bool value) => setState(() => dark = value);

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF39E58C);
    return MaterialApp(
      title: 'Meal Storage',
      debugShowCheckedModeBanner: false,
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF557B62)),
        scaffoldBackgroundColor: const Color(0xFFF7F4EA),
        cardTheme: const CardThemeData(
          color: Color(0xFFFFFEFA), elevation: 1,
          margin: EdgeInsets.zero,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF7F4EA), foregroundColor: Color(0xFF20251F),
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: green, brightness: Brightness.dark,
          primary: green,
        ),
        scaffoldBackgroundColor: const Color(0xFF080D0B),
        cardTheme: const CardThemeData(
          color: Color(0xFF111B16), elevation: 1,
          margin: EdgeInsets.zero,
        ),
      ),
      home: HomeShell(onThemeChanged: toggleTheme, dark: dark),
    );
  }
}
