import 'package:flutter/material.dart';

import 'home_page.dart';
import 'login_page.dart';
import 'models.dart';

class HrmApp extends StatefulWidget {
  const HrmApp({super.key});

  @override
  State<HrmApp> createState() => _HrmAppState();
}

class _HrmAppState extends State<HrmApp> {
  AppUser? _currentUser;

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF0F766E);

    return MaterialApp(
      title: 'KaryaHR',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: seed),
        scaffoldBackgroundColor: const Color(0xFFF4F7F8),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
          ),
        ),
        cardTheme: CardThemeData(
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        useMaterial3: true,
      ),
      home: _currentUser == null
          ? LoginPage(onLogin: (user) => setState(() => _currentUser = user))
          : HrmHomePage(
              currentUser: _currentUser!,
              onLogout: () => setState(() => _currentUser = null),
            ),
    );
  }
}
