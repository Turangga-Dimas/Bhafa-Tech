import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';

const _appBackground = Color(0xFFFAFAFA);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bhafa Tech',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          primary: Colors.teal,
          surface: _appBackground,
        ),
        scaffoldBackgroundColor: _appBackground,
        appBarTheme: const AppBarTheme(
          centerTitle: false,
          elevation: 0,
          backgroundColor: Colors.teal,
          foregroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: _appBackground,
          indicatorColor: Colors.teal.shade100,
        ),
      ),
      home: const SplashScreen(),
    );
  }
}
