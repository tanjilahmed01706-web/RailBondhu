import 'package:material_ui/material_ui.dart';

/// Tier 1 primitives — raw measured values.
///
/// This is the ONLY file permitted to hold raw color literals, durations,
/// curves, border radii, and font sizes. Every other file reads semantic
/// slots off [RBColors] / [RBMotion] / etc. via an asserting `of(context)`.
/// Primitives are named by measured value so the name stays true in both
/// themes and never inverts catastrophically.
abstract class RBPrimitives {
  RBPrimitives._();

  // ── Brand (shared across themes) ──────────────────────────────
  /// Navy #0a3a66 — primary brand.
  static const Color navy = Color(0xFF0A3A66);

  /// Teal #00bfa6 — accent / active (light).
  static const Color teal = Color(0xFF00BFA6);

  /// Teal #00d2b8 — accent / active (dark, raised luminance).
  static const Color tealActive = Color(0xFF00D2B8);

  /// Blue #2196f3 — information (light).
  static const Color blue = Color(0xFF2196F3);

  /// Blue #4da6ff — information (dark).
  static const Color blueInfo = Color(0xFF4DA6FF);

  /// Green #16b364 — success / on-time (light).
  static const Color green = Color(0xFF16B364);

  /// Green #2ecc71 — success / on-time (dark).
  static const Color greenOnTime = Color(0xFF2ECC71);

  /// Amber #ffb300 — warning / delay.
  static const Color amber = Color(0xFFFFB300);

  /// Red #e53935 — error / critical (light).
  static const Color red = Color(0xFFE53935);

  /// Red #ff5252 — error / critical (dark).
  static const Color redError = Color(0xFFFF5252);

  // ── Neutrals (light theme) ────────────────────────────────────
  /// L 96 — page background (light).
  static const Color neutralBgLight = Color(0xFFFFFFFF);

  /// L 90 — card surface (light).
  static const Color neutralSurfaceLight = Color(0xFFF8FAFC);

  /// L 12 — primary text (light).
  static const Color neutralTextLight = Color(0xFF0F172A);

  /// L 35 — secondary text (light).
  static const Color neutralText2Light = Color(0xFF475569);

  /// L 60 — muted text (light).
  static const Color neutralText3Light = Color(0xFF94A3B8);

  /// L 08 — hairline border (light).
  static const Color neutralBorderLight = Color(0xFFE2E8F0);

  // ── Neutrals (dark theme) ─────────────────────────────────────
  /// L 03 — deep navy background (dark).
  static const Color neutralBgDark = Color(0xFF062A4D);

  /// L 06 — card surface (dark).
  static const Color neutralSurfaceDark = Color(0xFF0A3A66);

  /// L 98 — primary text (dark).
  static const Color neutralTextDark = Color(0xFFFFFFFF);

  /// L 80 — secondary text (dark).
  static const Color neutralText2Dark = Color(0xFFBCD6EE);

  /// L 55 — muted text (dark).
  static const Color neutralText3Dark = Color(0xFF6F8DAB);

  /// L 15 — hairline border (dark).
  static const Color neutralBorderDark = Color(0xFF1E4A7A);

  // ── Shadow colors ─────────────────────────────────────────────
  /// Card shadow color (light).
  static const Color shadowLight = Color(0x1A000000); // ~10% black
  /// Card shadow color (dark).
  static const Color shadowDark = Color(0x66000000); // ~40% black
}

/// Tier 2 semantic color slots. Widgets read THESE, never a primitive.
///
/// One light and one dark instance, each attached to its [ThemeData].
/// Color is derived last from a canonical value — never a status's only
/// channel — and every stateful meaning keeps ≥3 non-color signals.
@immutable
class RBColors extends ThemeExtension<RBColors> {
  const RBColors({
    required this.background,
    required this.surface,
    required this.surfaceElevated,
    required this.onSurface,
    required this.onSurfaceMuted,
    required this.onSurfaceDim,
    required this.hairline,
    required this.primary,
    required this.onPrimary,
    required this.accent,
    required this.onAccent,
    required this.info,
    required this.success,
    required this.warning,
    required this.error,
    required this.shadowSm,
    required this.shadowMd,
    required this.shadowLg,
  });

  /// Page background.
  final Color background;

  /// Card / container surface.
  final Color surface;

  /// Slightly raised surface.
  final Color surfaceElevated;

  /// Primary text on surface.
  final Color onSurface;

  /// Secondary text.
  final Color onSurfaceMuted;

  /// Tertiary / muted text.
  final Color onSurfaceDim;

  /// Hairline borders.
  final Color hairline;

  /// Primary brand (navy).
  final Color primary;

  /// Text on primary.
  final Color onPrimary;

  /// Accent / active (teal).
  final Color accent;

  /// Text on accent.
  final Color onAccent;

  /// Information (blue).
  final Color info;

  /// Success / on-time (green).
  final Color success;

  /// Warning / delay (amber).
  final Color warning;

  /// Error / critical (red).
  final Color error;
  final Color shadowSm;
  final Color shadowMd;
  final Color shadowLg;

  /// Light theme instance.
  static const RBColors light = RBColors(
    background: Color(0xFFFFFFFF),
    surface: Color(0xFFF8FAFC),
    surfaceElevated: Color(0xFFEFF4F9),
    onSurface: Color(0xFF0F172A),
    onSurfaceMuted: Color(0xFF475569),
    onSurfaceDim: Color(0xFF94A3B8),
    hairline: Color(0xFFE2E8F0),
    primary: Color(0xFF0A3A66),
    onPrimary: Color(0xFFFFFFFF),
    accent: Color(0xFF00BFA6),
    onAccent: Color(0xFF000000),
    info: Color(0xFF2196F3),
    success: Color(0xFF16B364),
    warning: Color(0xFFFFB300),
    error: Color(0xFFE53935),
    shadowSm: Color(0x1A000000),
    shadowMd: Color(0x1A000000),
    shadowLg: Color(0x1A000000),
  );

  /// Dark theme instance.
  static const RBColors dark = RBColors(
    background: Color(0xFF062A4D),
    surface: Color(0xFF0A3A66),
    surfaceElevated: Color(0xFF0E4A7A),
    onSurface: Color(0xFFFFFFFF),
    onSurfaceMuted: Color(0xFFBCD6EE),
    onSurfaceDim: Color(0xFF6F8DAB),
    hairline: Color(0xFF1E4A7A),
    primary: Color(0xFF0A3A66),
    onPrimary: Color(0xFFFFFFFF),
    accent: Color(0xFF00D2B8),
    onAccent: Color(0xFF000000),
    info: Color(0xFF4DA6FF),
    success: Color(0xFF2ECC71),
    warning: Color(0xFFFFB300),
    error: Color(0xFFFF5252),
    shadowSm: Color(0x4D000000),
    shadowMd: Color(0x66000000),
    shadowLg: Color(0x80000000),
  );

  static RBColors of(BuildContext context) {
    final ext = Theme.of(context).extension<RBColors>();
    assert(
      ext != null,
      'RBColors missing from ThemeData. Build via RBTheme.buildAppTheme().',
    );
    return ext!;
  }

  @override
  RBColors copyWith({
    Color? background,
    Color? surface,
    Color? surfaceElevated,
    Color? onSurface,
    Color? onSurfaceMuted,
    Color? onSurfaceDim,
    Color? hairline,
    Color? primary,
    Color? onPrimary,
    Color? accent,
    Color? onAccent,
    Color? info,
    Color? success,
    Color? warning,
    Color? error,
    Color? shadowSm,
    Color? shadowMd,
    Color? shadowLg,
  }) {
    return RBColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      onSurface: onSurface ?? this.onSurface,
      onSurfaceMuted: onSurfaceMuted ?? this.onSurfaceMuted,
      onSurfaceDim: onSurfaceDim ?? this.onSurfaceDim,
      hairline: hairline ?? this.hairline,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      info: info ?? this.info,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      error: error ?? this.error,
      shadowSm: shadowSm ?? this.shadowSm,
      shadowMd: shadowMd ?? this.shadowMd,
      shadowLg: shadowLg ?? this.shadowLg,
    );
  }

  @override
  RBColors lerp(ThemeExtension<RBColors>? other, double t) {
    if (other is! RBColors) return this;
    // t < 0.5 snaps to this theme; t >= 0.5 snaps to the other.
    // Theme animation is disabled in the app, so this is a deliberate step.
    return t < 0.5 ? this : (other);
  }
}

/// Spacing scale (px). One source of truth for all component spacing.
class RBSpace {
  RBSpace._();
  static const double xs = 4; // tight spacing
  static const double s = 8; // component padding
  static const double m = 12; // section gaps
  static const double l = 16; // card padding
  static const double xl = 20; // section padding
  static const double xxl = 26; // major section gaps
}

/// Border radius scale (px).
class RBRadius {
  RBRadius._();
  static const double sm = 8; // small elements
  static const double md = 16; // cards
  static const double lg = 22; // large cards
  static const double full = 9999.0; // pills, avatars
}

/// Elevation / shadows.
class RBElevation {
  RBElevation._();
  static const BoxShadow sm = BoxShadow(
    color: Color(0x1A000000),
    blurRadius: 8,
    offset: Offset(0, 2),
  );
  static const BoxShadow md = BoxShadow(
    color: Color(0x1A000000),
    blurRadius: 24,
    offset: Offset(0, 8),
  );
  static const BoxShadow lg = BoxShadow(
    color: Color(0x1A000000),
    blurRadius: 40,
    offset: Offset(0, 20),
  );
}

/// Motion durations and curves.
class RBMotion {
  RBMotion._();
  static const Duration fast = Duration(
    milliseconds: 150,
  ); // button presses, toggles
  static const Duration base = Duration(
    milliseconds: 250,
  ); // screen transitions
  static const Duration slow = Duration(milliseconds: 400); // modal open/close
  static const Curve easeStandard =
      Curves.easeInOut; // cubic-bezier(0.4, 0, 0.2, 1)

  /// Resolves a motion duration, collapsing to zero under reduced motion.
  static Duration resolve(BuildContext context, Duration full) {
    return MediaQuery.disableAnimationsOf(context) ? Duration.zero : full;
  }
}

/// Minimum touch target (px), per the design system.
const double kRBTouchTarget = 44.0;
