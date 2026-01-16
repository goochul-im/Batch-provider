import 'package:flutter/material.dart';

class AppTheme {
  // macOS Terminal inspired colors
  static const Color terminalBackground = Color(0xFF1E1E1E);
  static const Color terminalSurface = Color(0xFF252526);
  static const Color terminalBorder = Color(0xFF3C3C3C);
  static const Color terminalGreen = Color(0xFF4EC9B0);
  static const Color terminalBlue = Color(0xFF569CD6);
  static const Color terminalYellow = Color(0xFFDCDCAA);
  static const Color terminalRed = Color(0xFFF44747);
  static const Color terminalPurple = Color(0xFFC586C0);
  static const Color terminalOrange = Color(0xFFCE9178);
  static const Color terminalCyan = Color(0xFF9CDCFE);
  static const Color terminalWhite = Color(0xFFD4D4D4);
  static const Color terminalGray = Color(0xFF808080);

  // Sidebar colors
  static const Color sidebarBackground = Color(0xFF181818);
  static const Color sidebarHover = Color(0xFF2A2A2A);
  static const Color sidebarSelected = Color(0xFF094771);

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: terminalBackground,
      primaryColor: terminalGreen,
      colorScheme: const ColorScheme.dark(
        primary: terminalGreen,
        secondary: terminalBlue,
        surface: terminalSurface,
        error: terminalRed,
        onPrimary: Colors.black,
        onSecondary: Colors.white,
        onSurface: terminalWhite,
        onError: Colors.white,
      ),
      fontFamily: 'Consolas',
      textTheme: const TextTheme(
        displayLarge: TextStyle(color: terminalWhite, fontFamily: 'Consolas'),
        displayMedium: TextStyle(color: terminalWhite, fontFamily: 'Consolas'),
        displaySmall: TextStyle(color: terminalWhite, fontFamily: 'Consolas'),
        headlineLarge: TextStyle(color: terminalWhite, fontFamily: 'Consolas'),
        headlineMedium: TextStyle(color: terminalWhite, fontFamily: 'Consolas'),
        headlineSmall: TextStyle(color: terminalWhite, fontFamily: 'Consolas'),
        titleLarge: TextStyle(color: terminalWhite, fontFamily: 'Consolas'),
        titleMedium: TextStyle(color: terminalWhite, fontFamily: 'Consolas'),
        titleSmall: TextStyle(color: terminalWhite, fontFamily: 'Consolas'),
        bodyLarge: TextStyle(color: terminalWhite, fontFamily: 'Consolas'),
        bodyMedium: TextStyle(color: terminalWhite, fontFamily: 'Consolas'),
        bodySmall: TextStyle(color: terminalGray, fontFamily: 'Consolas'),
        labelLarge: TextStyle(color: terminalWhite, fontFamily: 'Consolas'),
        labelMedium: TextStyle(color: terminalWhite, fontFamily: 'Consolas'),
        labelSmall: TextStyle(color: terminalGray, fontFamily: 'Consolas'),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: terminalSurface,
        foregroundColor: terminalWhite,
        elevation: 0,
        titleTextStyle: TextStyle(
          color: terminalWhite,
          fontSize: 14,
          fontWeight: FontWeight.w500,
          fontFamily: 'Consolas',
        ),
      ),
      cardTheme: CardThemeData(
        color: terminalSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: terminalBorder, width: 1),
        ),
      ),
      listTileTheme: const ListTileThemeData(
        textColor: terminalWhite,
        iconColor: terminalGray,
        selectedTileColor: sidebarSelected,
        selectedColor: terminalWhite,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: terminalBackground,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: terminalBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: terminalBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: terminalGreen, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        hintStyle: const TextStyle(color: terminalGray),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: terminalGreen,
          foregroundColor: Colors.black,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: terminalGreen,
        ),
      ),
      iconTheme: const IconThemeData(
        color: terminalGray,
        size: 20,
      ),
      dividerTheme: const DividerThemeData(
        color: terminalBorder,
        thickness: 1,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: terminalSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: terminalBorder),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: terminalSurface,
        contentTextStyle: const TextStyle(color: terminalWhite),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        behavior: SnackBarBehavior.floating,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: terminalSurface,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: terminalBorder),
        ),
        textStyle: const TextStyle(color: terminalWhite, fontSize: 12),
      ),
    );
  }

  // Light theme (optional)
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: const Color(0xFFF5F5F5),
      primaryColor: const Color(0xFF007ACC),
      colorScheme: const ColorScheme.light(
        primary: Color(0xFF007ACC),
        secondary: Color(0xFF6A9955),
        surface: Colors.white,
        error: Color(0xFFD32F2F),
      ),
      fontFamily: 'Consolas',
    );
  }
}
