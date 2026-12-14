import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color darkBotanicalGreen = Color(0xFF142B1A); 
  static const Color sageGreen = Color(0xFF8DAA91);
  static const Color goldAccent = Color(0xFFD4AF37);
  static const Color glassWhite = Color(0x1AFFFFFF);
  static const Color cardColor = Color(0xFF1C3524);

  static Color surfaceOf(BuildContext context) => Theme.of(context).cardColor;
  
  static Color dialogSurfaceOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkBotanicalGreen : Colors.white;

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: darkBotanicalGreen,
      primaryColor: goldAccent,
      cardColor: cardColor,
      colorScheme: const ColorScheme.dark(
        primary: goldAccent,
        secondary: sageGreen,
        surface: cardColor,
        onPrimary: Colors.black,
        onSecondary: Colors.white,
      ),
      textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme).copyWith(
        headlineMedium: GoogleFonts.philosopher(
          textStyle: const TextStyle(
            color: goldAccent,
            fontWeight: FontWeight.bold,
            fontSize: 28,
          ),
        ),
        titleLarge: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
        bodyMedium: const TextStyle(color: sageGreen, fontSize: 14),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: goldAccent,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: glassWhite,
        labelStyle: const TextStyle(color: sageGreen),
        prefixIconColor: sageGreen,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: goldAccent,
          foregroundColor: Colors.black,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          textStyle: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2),
        ),
      ),
      cardTheme: CardThemeData(
        color: cardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        elevation: 4,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadePageTransitionsBuilder(),
          TargetPlatform.iOS: FadePageTransitionsBuilder(),
        },
      ),
    );
  }

  static ThemeData get lightTheme {
    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: const Color(0xFFE9EFEC), // Match background gradient start
      primaryColor: const Color(0xFF1B3D26),
      cardColor: Colors.white.withOpacity(0.8), // Softer glass effect
      colorScheme: ColorScheme.light(
        primary: const Color(0xFF1B3D26),
        secondary: const Color(0xFFD4AF37),
        surface: Colors.white.withOpacity(0.8),
        onPrimary: Colors.white,
        onSecondary: Colors.black,
      ),
      textTheme: GoogleFonts.poppinsTextTheme(ThemeData.light().textTheme).copyWith(
        headlineMedium: GoogleFonts.philosopher(
          textStyle: const TextStyle(
            color: Color(0xFF1B3D26),
            fontWeight: FontWeight.bold,
            fontSize: 28,
          ),
        ),
        titleLarge: const TextStyle(color: Color(0xFF1B3D26), fontWeight: FontWeight.bold, fontSize: 18),
        bodyMedium: const TextStyle(color: Color(0xFF4A5D4E), fontSize: 14),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF1B3D26),
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: Colors.white),
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF1B3D26),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          textStyle: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2),
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white.withOpacity(0.8), // More transparent for better blending
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20), // More rounded for modern feel
          side: BorderSide(color: const Color(0xFF1B3D26).withOpacity(0.05)), // Subtle border
        ),
        elevation: 0, // Flat design with background blending
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadePageTransitionsBuilder(),
          TargetPlatform.iOS: FadePageTransitionsBuilder(),
        },
      ),
    );
  }
}

class FadePageTransitionsBuilder extends PageTransitionsBuilder {
  const FadePageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return FadeTransition(
      opacity: animation,
      child: child,
    );
  }
}
