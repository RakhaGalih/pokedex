import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color pokedexRed = Color(0xFFDC0A2D);
  static const Color pokedexRedDark = Color(0xFFB70926);
  static const Color background = Color(0xFFF6F8FC);
  static const Color surface = Colors.white;
  static const Color onAccent = Colors.white;
  static const Color textPrimary = Color(0xFF1D2433);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color border = Color(0xFFE5E7EB);
  static const Color error = Color(0xFFEF5350);
  static const Color errorSurface = Color(0xFFFFEBEE);
  static const Color artworkBgStart = Color(0xFFFFEBEE);
  static const Color artworkBgEnd = Color(0xFFF3F4F6);
  static const Color iconMuted = Color(0xFF9CA3AF);
  static const Color watermarkDark = Color(0xFFD1D5DB);
}

class AppSpacing {
  AppSpacing._();

  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 20.0;
  static const double xxl = 24.0;
}

class AppRadius {
  AppRadius._();

  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 18.0;
  static const double pill = 20.0;
  static const double header = 24.0;
  static const double sheet = 32.0;
}

class AppShadows {
  AppShadows._();

  static List<BoxShadow> get card => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.04),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ];

  static List<BoxShadow> get searchBar => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.08),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ];

  static const List<BoxShadow> header = [
    BoxShadow(
      color: Color(0x28DC0A2D),
      blurRadius: 16,
      offset: Offset(0, 6),
    ),
  ];
}

class PokemonTypeColors {
  PokemonTypeColors._();

  static const Map<String, Color> _colors = {
    'fire': Color(0xFFF57D31),
    'water': Color(0xFF6493EB),
    'grass': Color(0xFF74CB48),
    'electric': Color(0xFFF9CF30),
    'poison': Color(0xFFA43E9E),
    'bug': Color(0xFFA7B723),
    'flying': Color(0xFFA891EC),
    'ground': Color(0xFFDEC16B),
    'rock': Color(0xFFB69E31),
    'psychic': Color(0xFFFB5584),
    'ice': Color(0xFF9AD6DF),
    'dragon': Color(0xFF7037FF),
    'dark': Color(0xFF75574C),
    'fairy': Color(0xFFE69EAC),
    'fighting': Color(0xFFC12239),
    'ghost': Color(0xFF70559B),
    'steel': Color(0xFFB7B9D0),
    'normal': Color(0xFFAAA67F),
  };

  static Color fromType(String type) {
    return _colors[type.toLowerCase()] ?? const Color(0xFFAAA67F);
  }
}

class AppTheme {
  AppTheme._();

  static ThemeData get light => ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.pokedexRed,
          primary: AppColors.pokedexRed,
          surface: AppColors.background,
        ),
        scaffoldBackgroundColor: AppColors.background,
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          elevation: 0,
          scrolledUnderElevation: 0,
          backgroundColor: AppColors.pokedexRed,
          foregroundColor: Colors.white,
        ),
      );
}
