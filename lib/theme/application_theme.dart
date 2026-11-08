import 'package:flutter/material.dart';

class SylazyTheme {
  // Named colour constants for colour palette
  static const Color darkBackground = Color(0xFF0D0C15);
  static const Color cardGrey = Color(0xFF191826);
  static const Color borderGrey = Color(0xFF2C2A42);
  static const Color indigoAccent = Color(0xFF6366F1);
  static const Color lavenderAccent = Color(0xFFA5B4FC);
  static const Color whiteText = Color(0xFFF8FAFC);
  static const Color greyText = Color(0xFF94A3B8);

  // Dark theme builder
  static ThemeData buildDarkTheme() {
    return ThemeData(
      useMaterial3: true, // Google materia design rules
      brightness: Brightness.dark, // Dark mode
      scaffoldBackgroundColor: darkBackground,
      colorScheme: const ColorScheme.dark(
        primary: indigoAccent,
        secondary: lavenderAccent,
        surface: cardGrey,
        onSurface: whiteText,
      ),
      // Sets up top title bar theme and colour way
      appBarTheme: const AppBarTheme(
        backgroundColor: darkBackground,
        elevation: 0, // No drop shadow
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: whiteText,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
      ),
      // Sets up nav bar including theme and colour way
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: cardGrey,
        indicatorColor: indigoAccent.withValues(
          alpha: 0.22,
        ), // Glowing pill for current active tab hover
        labelBehavior: NavigationDestinationLabelBehavior
            .alwaysShow, // Force tab text labels to always show,
        // Changes the icon color depending on whether the tab is selected or not
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: lavenderAccent, size: 24);
          }
          return const IconThemeData(color: greyText, size: 22);
        }),
        // Changes the text label color and font weight for active and inactive
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            color: isSelected ? lavenderAccent : greyText,
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
          );
        }),
      ),
    );
  }
}
