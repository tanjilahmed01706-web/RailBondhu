import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

/// Builds both light and dark [ThemeData] for RailBondhu.
///
/// Hand-authored [ColorScheme]s (never `ColorScheme.fromSeed`) so every role
/// consumed is stated explicitly and dark is authored independently, not an
/// auto-flip. The [RBColors] [ThemeExtension] is attached to **both**
/// brightnesses.
ThemeData buildRBTheme(Brightness brightness) {
  final colors = brightness == Brightness.light
      ? RBColors.light
      : RBColors.dark;

  final ColorScheme colorScheme = ColorScheme(
    brightness: brightness,
    primary: colors.primary,
    onPrimary: colors.onPrimary,
    secondary: colors.accent,
    onSecondary: colors.onAccent,
    surface: colors.surface,
    onSurface: colors.onSurface,
    surfaceContainerHighest: colors.surfaceElevated,
    onSurfaceVariant: colors.onSurfaceMuted,
    outline: colors.hairline,
    outlineVariant: colors.hairline,
    error: colors.error,
    onError: colors.onPrimary,
    surfaceContainerHigh: colors.surfaceElevated,
  );

  final TextTheme textTheme = _buildTextTheme(brightness, colors);

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: colorScheme,
    textTheme: textTheme,
    primaryTextTheme: textTheme,
    // The RBColors extension carries every bespoke semantic slot.
    extensions: <ThemeExtension<Object?>>[colors],
    // No ink animations (splash + highlight) — reduced motion by default.
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    scaffoldBackgroundColor: colors.background,
    cardTheme: CardThemeData(
      color: colors.surface,
      elevation: 0,
      shadowColor: colors.shadowSm,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(RBRadius.md),
        side: BorderSide(color: colors.hairline, width: 1),
      ),
      margin: EdgeInsets.zero,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        elevation: 0,
        shadowColor: colors.shadowSm,
        minimumSize: const Size(kRBTouchTarget, kRBTouchTarget),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(RBRadius.sm),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: RBSpace.m,
          vertical: RBSpace.s,
        ),
        textStyle: const TextStyle(
          fontFamily: 'PlusJakartaSans',
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: colors.primary,
        side: BorderSide(color: colors.primary, width: 1.5),
        minimumSize: const Size(kRBTouchTarget, kRBTouchTarget),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(RBRadius.sm),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: RBSpace.m,
          vertical: RBSpace.s,
        ),
        textStyle: const TextStyle(
          fontFamily: 'PlusJakartaSans',
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: colors.accent,
        minimumSize: const Size(kRBTouchTarget, kRBTouchTarget),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(RBRadius.sm),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: RBSpace.s,
          vertical: RBSpace.s,
        ),
        textStyle: const TextStyle(
          fontFamily: 'PlusJakartaSans',
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.surfaceElevated,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(RBRadius.sm),
        borderSide: BorderSide(color: colors.hairline, width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(RBRadius.sm),
        borderSide: BorderSide(color: colors.hairline, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(RBRadius.sm),
        borderSide: BorderSide(color: colors.accent, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(RBRadius.sm),
        borderSide: BorderSide(color: colors.error, width: 1.5),
      ),
      hintStyle: TextStyle(
        color: colors.onSurfaceDim,
        fontFamily: 'PlusJakartaSans',
        fontSize: 14,
      ),
      labelStyle: TextStyle(
        color: colors.onSurfaceMuted,
        fontFamily: 'PlusJakartaSans',
        fontSize: 14,
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: RBSpace.m,
        vertical: RBSpace.s,
      ),
    ),
    dividerTheme: DividerThemeData(color: colors.hairline, thickness: 1),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: colors.surface,
      selectedItemColor: colors.accent,
      unselectedItemColor: colors.onSurfaceDim,
      type: BottomNavigationBarType.fixed,
      elevation: 0,
      selectedLabelStyle: const TextStyle(
        fontFamily: 'PlusJakartaSans',
        fontWeight: FontWeight.w600,
        fontSize: 12,
      ),
      unselectedLabelStyle: const TextStyle(
        fontFamily: 'PlusJakartaSans',
        fontWeight: FontWeight.w500,
        fontSize: 12,
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: colors.background,
      foregroundColor: colors.onSurface,
      elevation: 0,
      centerTitle: false,
      iconTheme: IconThemeData(color: colors.onSurface),
    ),
    // Never clamp the text scaler — text scales; rows size to content.
    // (Default Material behaviour keeps the scaler; we only declare intent.)
  );
}

/// Typography roles used throughout RailBondhu.
///
/// PlusJakartaSans for heading/body; NotoSansBengali for Bangla text with a
/// per-script fallback cascade so Bangla never falls through to an arbitrary
/// OS font.
class RBTypography {
  RBTypography._();

  static const String _jakarta = 'PlusJakartaSans';
  static const String _bengali = 'NotoSansBengali';

  /// Page titles, headings — 700–800, 17–34px.
  static TextStyle heading1(BuildContext context, {Color? color}) {
    final c = color ?? RBColors.of(context).onSurface;
    return TextStyle(
      fontFamily: _jakarta,
      fontWeight: FontWeight.w800,
      fontSize: 34,
      height: 1.1,
      color: c,
      fontFamilyFallback: const [_bengali],
    );
  }

  static TextStyle heading2(BuildContext context, {Color? color}) {
    final c = color ?? RBColors.of(context).onSurface;
    return TextStyle(
      fontFamily: _jakarta,
      fontWeight: FontWeight.w700,
      fontSize: 26,
      height: 1.2,
      color: c,
      fontFamilyFallback: const [_bengali],
    );
  }

  static TextStyle heading3(BuildContext context, {Color? color}) {
    final c = color ?? RBColors.of(context).onSurface;
    return TextStyle(
      fontFamily: _jakarta,
      fontWeight: FontWeight.w700,
      fontSize: 20,
      height: 1.25,
      color: c,
      fontFamilyFallback: const [_bengali],
    );
  }

  /// Body text — 400–600, 12–16px.
  static TextStyle body(
    BuildContext context, {
    Color? color,
    double size = 16,
  }) {
    final c = color ?? RBColors.of(context).onSurface;
    return TextStyle(
      fontFamily: _jakarta,
      fontWeight: FontWeight.w400,
      fontSize: size,
      height: 1.5,
      color: c,
      fontFamilyFallback: const [_bengali],
    );
  }

  static TextStyle bodySmall(BuildContext context, {Color? color}) {
    final c = color ?? RBColors.of(context).onSurfaceMuted;
    return TextStyle(
      fontFamily: _jakarta,
      fontWeight: FontWeight.w400,
      fontSize: 12,
      height: 1.5,
      color: c,
      fontFamilyFallback: const [_bengali],
    );
  }

  /// Metadata / captions — secondary text.
  static TextStyle caption(BuildContext context, {Color? color}) {
    final c = color ?? RBColors.of(context).onSurfaceMuted;
    return TextStyle(
      fontFamily: _jakarta,
      fontWeight: FontWeight.w500,
      fontSize: 12,
      height: 1.4,
      color: c,
      fontFamilyFallback: const [_bengali],
    );
  }

  /// Bangla text — NotoSansBengali first, Jakarta fallback.
  static TextStyle bangla(
    BuildContext context, {
    Color? color,
    double size = 16,
    FontWeight weight = FontWeight.w400,
  }) {
    final c = color ?? RBColors.of(context).onSurface;
    return TextStyle(
      fontFamily: _bengali,
      fontWeight: weight,
      fontSize: size,
      height: 1.6,
      color: c,
      fontFamilyFallback: const [_jakarta],
    );
  }

  /// Monospace for codes (train numbers, station codes).
  static TextStyle mono(
    BuildContext context, {
    Color? color,
    double size = 14,
  }) {
    final c = color ?? RBColors.of(context).onSurface;
    return TextStyle(
      fontFamily: 'IBMPlexMono',
      fontWeight: FontWeight.w500,
      fontSize: size,
      height: 1.4,
      color: c,
    );
  }
}

TextTheme _buildTextTheme(Brightness brightness, RBColors colors) {
  return TextTheme(
    displayLarge: heading1Brightness(colors.onSurface, 34, FontWeight.w800),
    displayMedium: heading1Brightness(colors.onSurface, 28, FontWeight.w800),
    displaySmall: heading1Brightness(colors.onSurface, 22, FontWeight.w700),
    headlineLarge: heading1Brightness(colors.onSurface, 26, FontWeight.w700),
    headlineMedium: heading1Brightness(colors.onSurface, 22, FontWeight.w700),
    headlineSmall: heading1Brightness(colors.onSurface, 20, FontWeight.w700),
    titleLarge: TextStyle(
      fontFamily: 'PlusJakartaSans',
      fontWeight: FontWeight.w600,
      fontSize: 18,
      height: 1.3,
      color: colors.onSurface,
      fontFamilyFallback: const ['NotoSansBengali'],
    ),
    titleMedium: TextStyle(
      fontFamily: 'PlusJakartaSans',
      fontWeight: FontWeight.w600,
      fontSize: 16,
      height: 1.4,
      color: colors.onSurface,
      fontFamilyFallback: const ['NotoSansBengali'],
    ),
    titleSmall: TextStyle(
      fontFamily: 'PlusJakartaSans',
      fontWeight: FontWeight.w500,
      fontSize: 14,
      height: 1.4,
      color: colors.onSurfaceMuted,
      fontFamilyFallback: const ['NotoSansBengali'],
    ),
    bodyLarge: TextStyle(
      fontFamily: 'PlusJakartaSans',
      fontWeight: FontWeight.w400,
      fontSize: 16,
      height: 1.5,
      color: colors.onSurface,
      fontFamilyFallback: const ['NotoSansBengali'],
    ),
    bodyMedium: TextStyle(
      fontFamily: 'PlusJakartaSans',
      fontWeight: FontWeight.w400,
      fontSize: 14,
      height: 1.5,
      color: colors.onSurface,
      fontFamilyFallback: const ['NotoSansBengali'],
    ),
    bodySmall: TextStyle(
      fontFamily: 'PlusJakartaSans',
      fontWeight: FontWeight.w400,
      fontSize: 12,
      height: 1.5,
      color: colors.onSurfaceMuted,
      fontFamilyFallback: const ['NotoSansBengali'],
    ),
    labelLarge: TextStyle(
      fontFamily: 'PlusJakartaSans',
      fontWeight: FontWeight.w600,
      fontSize: 14,
      height: 1.4,
      color: colors.onSurface,
      fontFamilyFallback: const ['NotoSansBengali'],
    ),
    labelMedium: TextStyle(
      fontFamily: 'PlusJakartaSans',
      fontWeight: FontWeight.w500,
      fontSize: 12,
      height: 1.4,
      color: colors.onSurfaceMuted,
      fontFamilyFallback: const ['NotoSansBengali'],
    ),
    labelSmall: TextStyle(
      fontFamily: 'PlusJakartaSans',
      fontWeight: FontWeight.w500,
      fontSize: 11,
      height: 1.4,
      color: colors.onSurfaceDim,
      fontFamilyFallback: const ['NotoSansBengali'],
    ),
  );
}

TextStyle heading1Brightness(Color color, double size, FontWeight weight) {
  return TextStyle(
    fontFamily: 'PlusJakartaSans',
    fontWeight: weight,
    fontSize: size,
    height: 1.1,
    color: color,
    fontFamilyFallback: const ['NotoSansBengali'],
  );
}
