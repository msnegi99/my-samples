import 'package:flutter/material.dart';
import 'package:flutter_widget_showcase/views/mainview.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Define the color palette
    const Color scaffoldBackgroundColor = Color(0xFF1A1A2E);
    const Color appBarColor = Color(0xFF16213E);
    const Color primaryColor = Color(0xFF00B0FF);

    // Create the theme data
    final ThemeData theme = ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: scaffoldBackgroundColor,
      appBarTheme: const AppBarTheme(
        backgroundColor: appBarColor,
        elevation: 4,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      colorScheme: const ColorScheme.dark(
        primary: primaryColor,
        secondary: primaryColor,
        surface: Color(0xFF1F294A), // Card color
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: Colors.white,
        onError: Colors.white,
        error: Colors.redAccent,
      ),
      textTheme: GoogleFonts.interTextTheme(
        ThemeData(brightness: Brightness.dark).textTheme,
      ).copyWith(
        bodyLarge: const TextStyle(color: Colors.white),
        bodyMedium: const TextStyle(color: Colors.white70),
        headlineLarge: const TextStyle(fontWeight: FontWeight.bold),
        headlineMedium: const TextStyle(fontWeight: FontWeight.bold),
        headlineSmall: const TextStyle(fontWeight: FontWeight.bold),
        titleLarge: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        titleMedium: const TextStyle(color: Colors.white70),
      ),
      useMaterial3: true,
    );

    return MaterialApp(
      title: 'Flutter Widget Showcase',
      theme: theme,
      debugShowCheckedModeBanner: false,
      home: const MainView(),
    );
  }
}