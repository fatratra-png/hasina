import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';

import '../core/widgets/hasina_icon.dart';

/// HASINA colors that [ColorScheme] has no slot for.
@immutable
class HasinaColors extends ThemeExtension<HasinaColors> {
  const HasinaColors({
    required this.background,
    required this.textSecondary,
    required this.accent,
    required this.border,
    required this.success,
    required this.fill,
  });

  final Color background;
  final Color textSecondary;
  final Color accent;
  final Color border;
  final Color success;

  /// Grouped controls and the press highlight.
  final Color fill;

  @override
  HasinaColors copyWith({
    Color? background,
    Color? textSecondary,
    Color? accent,
    Color? border,
    Color? success,
    Color? fill,
  }) => HasinaColors(
    background: background ?? this.background,
    textSecondary: textSecondary ?? this.textSecondary,
    accent: accent ?? this.accent,
    border: border ?? this.border,
    success: success ?? this.success,
    fill: fill ?? this.fill,
  );

  @override
  HasinaColors lerp(HasinaColors? other, double t) {
    if (other == null) return this;
    return HasinaColors(
      background: Color.lerp(background, other.background, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      border: Color.lerp(border, other.border, t)!,
      success: Color.lerp(success, other.success, t)!,
      fill: Color.lerp(fill, other.fill, t)!,
    );
  }
}

/// The approved "Encre bleue" palette (docs/product-spec.md §5).
/// The only place in the app where color values are written.
abstract final class EncreBleue {
  static const light = (
    primary: Color(0xFF1F3A5F),
    onPrimary: Color(0xFFFFFFFF),
    secondary: Color(0xFF4A6B8A),
    background: Color(0xFFFAF8F4),
    surface: Color(0xFFFFFFFF),
    text: Color(0xFF1A1D23),
    textSecondary: Color(0xFF4B5563),
    accent: Color(0xFFB4532A),
    border: Color(0xFFD9DEE5),
    success: Color(0xFF2E7D4F),
    error: Color(0xFFB3261E),
  );

  static const dark = (
    primary: Color(0xFF9DB8DB),
    onPrimary: Color(0xFF0E1A2B),
    secondary: Color(0xFF7F9BB8),
    background: Color(0xFF101418),
    surface: Color(0xFF1A2028),
    text: Color(0xFFECEFF3),
    textSecondary: Color(0xFFA9B2BD),
    accent: Color(0xFFF0A37A),
    border: Color(0xFF2E3742),
    success: Color(0xFF7BC79A),
    error: Color(0xFFF2B8B5),
  );
}

typedef _Palette = ({
  Color primary,
  Color onPrimary,
  Color secondary,
  Color background,
  Color surface,
  Color text,
  Color textSecondary,
  Color accent,
  Color border,
  Color success,
  Color error,
});

/// Interface font: designed for low-vision readers.
const uiFontFamily = 'AtkinsonHyperlegibleNext';

/// Scripture and hymn text: a serif built for long reading on screens.
const readingFontFamily = 'Literata';

ThemeData buildTheme(Brightness brightness) {
  final _Palette p = brightness == Brightness.light
      ? EncreBleue.light
      : EncreBleue.dark;
  // Grouped-control fill (segments, search, tonal buttons) and the press
  // highlight, derived from the palette so no new color value is added.
  // In dark mode cards are lighter than the page, so the fill starts from
  // the card color to stay visible on both.
  final light = brightness == Brightness.light;
  final fill = Color.alphaBlend(
    p.primary.withValues(alpha: light ? 0.09 : 0.16),
    light ? p.background : p.surface,
  );
  final scheme = ColorScheme(
    brightness: brightness,
    primary: p.primary,
    onPrimary: p.onPrimary,
    secondary: p.secondary,
    onSecondary: p.onPrimary,
    error: p.error,
    onError: brightness == Brightness.light ? p.surface : p.background,
    surface: p.surface,
    onSurface: p.text,
    onSurfaceVariant: p.textSecondary,
    surfaceContainerHighest: fill,
    outline: p.border,
    outlineVariant: p.border,
    tertiary: p.accent,
  );
  final rounded16 = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(16),
  );

  return ThemeData(
    fontFamily: uiFontFamily,
    colorScheme: scheme,
    scaffoldBackgroundColor: p.background,
    // Feedback lands on press-down as a flat highlight, not a delayed ripple.
    splashFactory: NoSplash.splashFactory,
    highlightColor: fill,
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        // Slides in from the trailing edge, back along the same path, and
        // can be dragged back from the leading edge.
        TargetPlatform.android: CupertinoPageTransitionsBuilder(),
      },
    ),
    actionIconTheme: ActionIconThemeData(
      backButtonIconBuilder: (context) =>
          const HasinaIcon(HasinaIcons.chevronLeft, size: 28),
    ),
    appBarTheme: AppBarThemeData(
      backgroundColor: p.background,
      foregroundColor: p.text,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        fontFamily: uiFontFamily,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: p.text,
      ),
    ),
    extensions: [
      HasinaColors(
        background: p.background,
        textSecondary: p.textSecondary,
        accent: p.accent,
        border: p.border,
        success: p.success,
        fill: fill,
      ),
    ],
    // Accessibility baseline: 18sp body text, 56dp primary buttons.
    // Tracking tightens as size grows; leading loosens as size shrinks.
    textTheme: const TextTheme(
      headlineLarge: TextStyle(
        fontSize: 34,
        height: 1.1,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.7,
      ),
      headlineMedium: TextStyle(
        fontSize: 30,
        height: 1.15,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.45,
      ),
      headlineSmall: TextStyle(
        fontSize: 26,
        height: 1.2,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      ),
      titleLarge: TextStyle(
        fontSize: 22,
        height: 1.25,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
      ),
      titleMedium: TextStyle(
        fontSize: 20,
        height: 1.3,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: TextStyle(fontSize: 20, height: 1.5),
      bodyMedium: TextStyle(fontSize: 18, height: 1.5),
      labelLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
    ).apply(bodyColor: p.text, displayColor: p.text),
    cardTheme: CardThemeData(
      color: p.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      clipBehavior: Clip.antiAlias,
    ),
    listTileTheme: ListTileThemeData(
      minTileHeight: 64,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      titleTextStyle: TextStyle(
        fontFamily: uiFontFamily,
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: p.text,
      ),
      subtitleTextStyle: TextStyle(
        fontFamily: uiFontFamily,
        fontSize: 17,
        color: p.textSecondary,
      ),
      iconColor: p.textSecondary,
    ),
    dividerTheme: DividerThemeData(color: p.border, space: 1, thickness: 1),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 56),
        shape: rounded16,
        textStyle: const TextStyle(
          fontFamily: uiFontFamily,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
    // Tonal: a filled shape reads as a button without a hairline border.
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 56),
        shape: rounded16,
        side: BorderSide.none,
        backgroundColor: fill,
        foregroundColor: p.text,
        disabledBackgroundColor: fill.withValues(alpha: 0.5),
        textStyle: const TextStyle(
          fontFamily: uiFontFamily,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        side: const WidgetStatePropertyAll(BorderSide.none),
        shape: WidgetStatePropertyAll(rounded16),
        textStyle: const WidgetStatePropertyAll(
          TextStyle(
            fontFamily: uiFontFamily,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        backgroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? p.primary : fill,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? p.onPrimary : p.text,
        ),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: const StadiumBorder(),
      side: BorderSide(color: p.border, width: 1.5),
      backgroundColor: Colors.transparent,
      selectedColor: p.primary,
      checkmarkColor: p.onPrimary,
      showCheckmark: false,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      // Material 3 chips ignore secondaryLabelStyle: the selected label
      // color has to come from a state-aware color here.
      labelStyle: TextStyle(
        fontFamily: uiFontFamily,
        fontSize: 17,
        fontWeight: FontWeight.w700,
        color: WidgetStateColor.resolveWith(
          (s) => s.contains(WidgetState.selected) ? p.onPrimary : p.text,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: fill,
      hintStyle: TextStyle(color: p.textSecondary),
      contentPadding: const EdgeInsets.symmetric(vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: p.primary, width: 2),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStatePropertyAll(p.surface),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? p.primary : p.textSecondary,
      ),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    navigationBarTheme: NavigationBarThemeData(
      // Translucent: the shell blurs the content scrolling underneath.
      backgroundColor: p.background.withValues(alpha: 0.82),
      elevation: 0,
      height: 76,
      indicatorColor: p.primary.withValues(alpha: 0.16),
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          size: 28,
          color: states.contains(WidgetState.selected)
              ? p.primary
              : p.textSecondary,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontFamily: uiFontFamily,
          // 13sp keeps "Fandraisana" on one line in a fifth of a phone width.
          fontSize: 13,
          letterSpacing: -0.1,
          fontWeight: FontWeight.w600,
          color: states.contains(WidgetState.selected) ? p.primary : p.text,
        ),
      ),
    ),
  );
}
