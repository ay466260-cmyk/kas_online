import 'package:flutter/material.dart';

import 'login.dart';
import 'kas_data.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await KasData.loadData();

  runApp(const FimaleApp());
}

class FimaleApp extends StatelessWidget {
  const FimaleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      // Nama aplikasi
      title: 'FIMALE',

      // Tema utama FIMALE
      theme: ThemeData(
        primaryColor: const Color(0xFF0080FF),

        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0080FF),
        ),

        fontFamily: 'Arial',

        scaffoldBackgroundColor:
            const Color(0xFFF5F7FA),

        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0080FF),
          foregroundColor: Colors.white,
          elevation: 0,
        ),

        elevatedButtonTheme:
            ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor:
                const Color(0xFF0080FF),
            foregroundColor: Colors.white,
          ),
        ),
      ),

      home: const LoginPage(),
    );
  }
}