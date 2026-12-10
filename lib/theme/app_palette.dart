import 'package:flutter/material.dart';

/// Soft pastel + forest-teal palette inspired by calm wellness UI.
class PastelToken {
  final Color surface;
  final Color accent;
  final Color deep;

  const PastelToken({
    required this.surface,
    required this.accent,
    required this.deep,
  });
}

class AppPalette {
  AppPalette._();

  // Core Light Surfaces
  static const Color creamBg = Color(0xFFFAF8F4);
  static const Color cardWhite = Color(0xFFFFFFFF);
  static const Color softPillBg = Color(0xFFF1EEE8);

  // Core Dark Surfaces
  static const Color darkBg = Color(0xFF111716);
  static const Color darkCard = Color(0xFF1A2220);
  static const Color darkPillBg = Color(0xFF232D2B);

  // Brand Primary (Calming Forest Teal)
  static const Color forestTeal = Color(0xFF1B5E5A);
  static const Color forestTealLight = Color(0xFF2B7A75);
  static const Color mintTint = Color(0xFFDDF0E9);

  // Typography
  static const Color inkPrimary = Color(0xFF1D2B29);
  static const Color inkSecondary = Color(0xFF6B7B78);
  static const Color darkInkPrimary = Color(0xFFF1F5F4);
  static const Color darkInkSecondary = Color(0xFF9FB0AC);

  // Pastel Tokens (Lavender, Mint, Peach, Butter, Sky)
  static const PastelToken lavender = PastelToken(
    surface: Color(0xFFECE6FA),
    accent: Color(0xFF8368CE),
    deep: Color(0xFF4B3788),
  );
  static const PastelToken mint = PastelToken(
    surface: Color(0xFFE2F3EA),
    accent: Color(0xFF4AA373),
    deep: Color(0xFF1B5E5A),
  );
  static const PastelToken peach = PastelToken(
    surface: Color(0xFFFDECE4),
    accent: Color(0xFFE57F5C),
    deep: Color(0xFF9C4527),
  );
  static const PastelToken butter = PastelToken(
    surface: Color(0xFFFEF4D7),
    accent: Color(0xFFE3AE36),
    deep: Color(0xFF8E6310),
  );
  static const PastelToken sky = PastelToken(
    surface: Color(0xFFE3F1FD),
    accent: Color(0xFF5A9CE0),
    deep: Color(0xFF265C94),
  );

  static const List<PastelToken> subjectTokens = [
    lavender,
    mint,
    peach,
    butter,
    sky,
  ];

  static PastelToken tokenFor(int index) =>
      subjectTokens[index % subjectTokens.length];

  static List<BoxShadow> softShadow(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (isDark) {
      return [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.22),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ];
    }
    return [
      BoxShadow(
        color: const Color(0xFF1B5E5A).withValues(alpha: 0.05),
        blurRadius: 18,
        offset: const Offset(0, 6),
      ),
    ];
  }

  static ThemeData buildTheme(Brightness brightness) {
    final isLight = brightness == Brightness.light;
    final scheme = ColorScheme.fromSeed(
      seedColor: forestTeal,
      brightness: brightness,
      primary: isLight ? forestTeal : const Color(0xFF58B9B2),
      onPrimary: isLight ? Colors.white : const Color(0xFF0B2523),
      primaryContainer: isLight ? mintTint : const Color(0xFF1D3E3B),
      onPrimaryContainer: isLight ? forestTeal : const Color(0xFFCDEEE9),
      surface: isLight ? cardWhite : darkCard,
      onSurface: isLight ? inkPrimary : darkInkPrimary,
      onSurfaceVariant: isLight ? inkSecondary : darkInkSecondary,
      surfaceContainerHighest: isLight ? softPillBg : darkPillBg,
      outlineVariant: isLight
          ? const Color(0xFFE6E2D8)
          : const Color(0xFF2B3735),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      brightness: brightness,
      scaffoldBackgroundColor: isLight ? creamBg : darkBg,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: scheme.onSurface,
      ),
      cardTheme: CardThemeData(
        color: isLight ? cardWhite : darkCard,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 74,
        elevation: 0,
        backgroundColor: isLight ? cardWhite : darkCard,
        indicatorColor: isLight ? mintTint : const Color(0xFF204541),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected
                ? (isLight ? forestTeal : const Color(0xFF7AD6CF))
                : scheme.onSurfaceVariant,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected
                ? (isLight ? forestTeal : const Color(0xFF7AD6CF))
                : scheme.onSurfaceVariant,
          );
        }),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant.withValues(alpha: 0.6),
        thickness: 1,
        space: 1,
      ),
    );
  }
}
