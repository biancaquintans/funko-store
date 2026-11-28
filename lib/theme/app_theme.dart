import 'package:flutter/material.dart';

/// Paleta oficial da loja: roxo, preto e branco.
/// Use SEMPRE estas cores em vez de Colors.xxx para manter o padrão.
class AppColors {
  static const Color roxo = Color(0xFF7C3AED);
  static const Color roxoEscuro = Color(0xFF5B21B6);
  static const Color roxoClaro = Color(0xFFEDE7FB);
  static const Color preto = Color(0xFF0E0E12);
  static const Color pretoSuave = Color(0xFF1C1B22);
  static const Color branco = Colors.white;
  static const Color fundo = Color(0xFFF6F5F9);
  static const Color borda = Color(0xFFE4E2EA);
  static const Color textoSecundario = Color(0xFF6B6A75);

  /// Usado só para mensagens de erro (padrão de acessibilidade).
  static const Color erro = Color(0xFFD32F2F);

  static const LinearGradient gradienteMarca = LinearGradient(
    colors: [preto, roxoEscuro, roxo],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

class AppTheme {
  static ThemeData get tema {
    final esquema = ColorScheme.fromSeed(
      seedColor: AppColors.roxo,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.roxo,
      onPrimary: AppColors.branco,
      secondary: AppColors.preto,
      onSecondary: AppColors.branco,
      surface: AppColors.branco,
      onSurface: AppColors.preto,
      error: AppColors.erro,
    );

    final bordaPadrao = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.borda),
    );

    final formaBotao = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: esquema,
      scaffoldBackgroundColor: AppColors.fundo,
      appBarTheme: const AppBarThemeData(
        backgroundColor: AppColors.preto,
        foregroundColor: AppColors.branco,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: AppColors.branco,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.roxo,
          foregroundColor: AppColors.branco,
          disabledBackgroundColor: AppColors.borda,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          shape: formaBotao,
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.preto,
          foregroundColor: AppColors.branco,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          shape: formaBotao,
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.preto,
          side: const BorderSide(color: AppColors.preto, width: 1.4),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          shape: formaBotao,
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.roxo,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: AppColors.branco,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: bordaPadrao,
        enabledBorder: bordaPadrao,
        focusedBorder: bordaPadrao.copyWith(
          borderSide: const BorderSide(color: AppColors.roxo, width: 2),
        ),
        errorBorder: bordaPadrao.copyWith(
          borderSide: const BorderSide(color: AppColors.erro),
        ),
        prefixIconColor: AppColors.textoSecundario,
      ),
      cardTheme: CardThemeData(
        color: AppColors.branco,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.borda),
        ),
      ),
      tabBarTheme: const TabBarThemeData(
        labelColor: AppColors.branco,
        unselectedLabelColor: Color(0xB3FFFFFF),
        indicatorColor: AppColors.roxo,
        dividerColor: Colors.transparent,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.preto,
        contentTextStyle: const TextStyle(color: AppColors.branco),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.branco,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      dividerTheme: const DividerThemeData(color: AppColors.borda),
      progressIndicatorTheme:
          const ProgressIndicatorThemeData(color: AppColors.roxo),
    );
  }
}
