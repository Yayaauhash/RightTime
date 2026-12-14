import 'package:flutter/material.dart';

abstract final class AppTheme {
  static const ink = Color(0xFF172B4D);
  static const forest = Color(0xFF2563EB);
  static const mint = Color(0xFFDBEAFE);
  static const paper = Color(0xFFF3F5F9);
  static const coral = Color(0xFFA44732);
  static const mutedInk = Color(0xFF52627A);
  static const border = Color(0xFFD8E0EC);

  static ThemeData get light {
    const colorScheme = ColorScheme.light(
      primary: forest,
      onPrimary: Colors.white,
      primaryContainer: mint,
      onPrimaryContainer: Color(0xFF1E3A8A),
      secondary: coral,
      onSecondary: Colors.white,
      secondaryContainer: Color(0xFFF7E9E4),
      onSecondaryContainer: Color(0xFF55291F),
      surface: Colors.white,
      onSurface: ink,
      surfaceContainerLow: paper,
      surfaceContainerHighest: Color(0xFFE7ECF3),
      onSurfaceVariant: mutedInk,
      outline: Color(0xFF718096),
      outlineVariant: border,
      error: Color(0xFFB3261E),
      onError: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: paper,
      appBarTheme: const AppBarTheme(
        backgroundColor: paper,
        foregroundColor: ink,
        elevation: 0,
        centerTitle: false,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: colorScheme.primaryContainer,
        elevation: 4,
        shadowColor: const Color(0x33202F44),
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final color = states.contains(WidgetState.selected)
              ? colorScheme.onSurface
              : colorScheme.onSurfaceVariant;
          return TextStyle(color: color, fontWeight: FontWeight.w600);
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: forest, width: 1.5),
        ),
        labelStyle: const TextStyle(color: mutedInk),
        floatingLabelStyle: const TextStyle(color: forest),
        hintStyle: const TextStyle(color: mutedInk),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: Color(0xFFC8D4E6), width: 1),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Colors.white,
        labelStyle: const TextStyle(
          color: Color(0xFF172B4D),
          fontWeight: FontWeight.w600,
        ),
        side: const BorderSide(color: border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      dividerTheme: const DividerThemeData(color: Color(0xFFDCE5DF)),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: forest,
        selectionColor: Color(0x553F8069),
        selectionHandleColor: forest,
      ),
    );
  }

  static ThemeData get dark {
    const colorScheme = ColorScheme.dark(
      primary: Color(0xFF93C5FD),
      onPrimary: Color(0xFF102747),
      primaryContainer: Color(0xFF1E3A8A),
      onPrimaryContainer: Color(0xFFDBEAFE),
      secondary: Color(0xFFFFB39F),
      onSecondary: Color(0xFF482117),
      secondaryContainer: Color(0xFF60382E),
      onSecondaryContainer: Color(0xFFFFDBD1),
      surface: Color(0xFF171E1A),
      onSurface: Color(0xFFE4EAE5),
      surfaceContainerLow: Color(0xFF1D2621),
      surfaceContainerHighest: Color(0xFF343F38),
      onSurfaceVariant: Color(0xFFC1CBDA),
      outline: Color(0xFF8D9B91),
      outlineVariant: Color(0xFF424D46),
      error: Color(0xFFFFB4AB),
      onError: Color(0xFF690005),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        centerTitle: false,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colorScheme.surface,
        indicatorColor: colorScheme.primaryContainer,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final color = states.contains(WidgetState.selected)
              ? colorScheme.onSurface
              : colorScheme.onSurfaceVariant;
          return TextStyle(color: color, fontWeight: FontWeight.w600);
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerLow,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
        ),
        hintStyle: TextStyle(color: colorScheme.onSurfaceVariant),
      ),
      cardTheme: CardThemeData(
        color: colorScheme.surfaceContainerLow,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colorScheme.primaryContainer,
        labelStyle: TextStyle(
          color: colorScheme.onPrimaryContainer,
          fontWeight: FontWeight.w500,
        ),
        side: BorderSide.none,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      dividerTheme: DividerThemeData(color: colorScheme.outlineVariant),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: colorScheme.primary,
        selectionColor: colorScheme.primary.withValues(alpha: 0.35),
        selectionHandleColor: colorScheme.primary,
      ),
    );
  }
}
