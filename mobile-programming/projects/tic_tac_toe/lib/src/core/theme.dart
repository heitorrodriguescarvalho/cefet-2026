import 'package:flutter/material.dart';
import 'package:tic_tac_toe/src/core/app_colors.dart';

class AppTheme {
  static ThemeData get temaClaro {
    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.fundoClaro,
      primaryColor: AppColors.azulPrimario,
      colorScheme: const ColorScheme.light(
        primary: AppColors.azulPrimario,
        surface: AppColors.superficieBranca,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.azulPrimario,
        foregroundColor: AppColors.superficieBranca,
        elevation: 0,
        centerTitle: true,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.azulPrimario,
          foregroundColor: AppColors.superficieBranca,
          minimumSize: const Size(double.infinity, 50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          color: AppColors.textoEscuro,
          fontWeight: FontWeight.bold,
        ),
        titleLarge: TextStyle(
          color: AppColors.textoEscuro,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
