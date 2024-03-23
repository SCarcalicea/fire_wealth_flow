import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// This provider represents the core component for the theme of the entire application.
class ThemeModel extends ChangeNotifier {
  ThemeData _currentTheme = lightTheme();

  ThemeData get currentTheme => _currentTheme;

  void toggleTheme() {
    if (_currentTheme.colorScheme.brightness == Brightness.light) {
      _currentTheme = darkTheme();
    } else {
      _currentTheme = lightTheme();
    }
    notifyListeners();
  }

  // Base colors
  static MaterialColor seedColor = Colors.purple;

  static ThemeData lightTheme() {
    return ThemeData(
        cardColor: Colors.white,
        navigationBarTheme: navigationBarThemeData(),
        colorScheme: commonColorScheme(false),
        primaryColor: const Color(0xff2457C5),
        useMaterial3: true,
        textTheme: commonTextTheme());
  }

  static ThemeData darkTheme() {
    return ThemeData(
        cardColor: Colors.grey,
        navigationBarTheme: navigationBarThemeData(),
        colorScheme: commonColorScheme(true),
        primaryColor: Colors.deepPurple,
        useMaterial3: true,
        textTheme: commonTextTheme());
  }

  static ColorScheme commonColorScheme(bool isDarkTheme) {
    return ColorScheme.fromSeed(
        seedColor: const Color(0xff2457C5),
        brightness: isDarkTheme ? Brightness.dark : Brightness.light);
  }

  static TextTheme commonTextTheme() {
    return TextTheme(
      // Titles (app bar titles)
      displayLarge: GoogleFonts.permanentMarker(
          fontSize: 57, fontWeight: FontWeight.bold),
      displayMedium: GoogleFonts.permanentMarker(
          fontSize: 45, fontWeight: FontWeight.bold),
      displaySmall: GoogleFonts.permanentMarker(
          fontSize: 36, fontWeight: FontWeight.bold),

      // Headlines (Important text)
      headlineLarge:
          GoogleFonts.sourceCodePro(fontSize: 32, fontWeight: FontWeight.bold),
      headlineMedium:
          GoogleFonts.sourceCodePro(fontSize: 28, fontWeight: FontWeight.bold),
      headlineSmall:
          GoogleFonts.sourceCodePro(fontSize: 24, fontWeight: FontWeight.bold),

      // Labels for widgets
      labelLarge:
          GoogleFonts.sourceCodePro(fontSize: 14, fontWeight: FontWeight.w500),
      labelMedium:
          GoogleFonts.sourceCodePro(fontSize: 12, fontWeight: FontWeight.w500),
      labelSmall:
          GoogleFonts.sourceCodePro(fontSize: 11, fontWeight: FontWeight.w500),

      // Titles
      titleLarge:
          GoogleFonts.sourceCodePro(fontSize: 22, fontWeight: FontWeight.w900),
      titleMedium:
          GoogleFonts.sourceCodePro(fontSize: 16, fontWeight: FontWeight.w900),
      titleSmall:
          GoogleFonts.sourceCodePro(fontSize: 14, fontWeight: FontWeight.w900),

      bodyLarge: GoogleFonts.sourceCodePro(),
      bodyMedium: GoogleFonts.sourceCodePro(),
      bodySmall: GoogleFonts.sourceCodePro(),
    );
  }

  static NavigationBarThemeData navigationBarThemeData() {
    return NavigationBarThemeData(
      labelTextStyle: MaterialStateProperty.resolveWith((states) {
        // Define different text styles based on different states
        if (states.contains(MaterialState.selected)) {
          // Return selected text style
          return GoogleFonts.permanentMarker(
              fontSize: 12, fontWeight: FontWeight.bold);
        } else {
          // Return unselected text style
          return GoogleFonts.permanentMarker(fontSize: 12);
        }
      }),
    );
  }
}
