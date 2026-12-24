import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:rafiq_alwird/core/app_theme.dart';
import 'package:rafiq_alwird/core/supabase_config.dart';
import 'package:rafiq_alwird/screens/main_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: SupabaseConfig.url,
    anonKey: SupabaseConfig.anonKey,
  );

  runApp(const RafiqAlWirdApp());
}

class RafiqAlWirdApp extends StatefulWidget {
  const RafiqAlWirdApp({super.key});

  @override
  State<RafiqAlWirdApp> createState() => _RafiqAlWirdAppState();
}

class _RafiqAlWirdAppState extends State<RafiqAlWirdApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.light
          ? ThemeMode.dark
          : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'رفيق الورد',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _themeMode,
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: MainShell(
          isDarkMode: _themeMode == ThemeMode.dark,
          onToggleTheme: _toggleTheme,
        ),
      ),
    );
  }
}
