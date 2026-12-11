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
  });

  final Color background;
  final Color textSecondary;
  final Color accent;
  final Color border;
  final Color success;

  @override
  HasinaColors copyWith({
    Color? background,
    Color? textSecondary,
    Color? accent,
    Color? border,
    Color? success,
  }) => HasinaColors(
    background: background ?? this.background,
    textSecondary: textSecondary ?? this.textSecondary,
    accent: accent ?? this.accent,
    border: border ?? this.border,
    success: success ?? this.success,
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
    outline: p.border,
    outlineVariant: p.border,
    tertiary: p.accent,
  );

  return ThemeData(
    fontFamily: uiFontFamily,
    colorScheme: scheme,
    scaffoldBackgroundColor: p.background,
    actionIconTheme: ActionIconThemeData(
      backButtonIconBuilder: (context) =>
          const HasinaIcon(HasinaIcons.chevronLeft, size: 28),
    ),
    appBarTheme: AppBarThemeData(
      backgroundColor: p.background,
      foregroundColor: p.text,
      surfaceTintColor: Colors.transparent,
    ),
    extensions: [
      HasinaColors(
        background: p.background,
        textSecondary: p.textSecondary,
        accent: p.accent,
        border: p.border,
        success: p.success,
      ),
    ],
    // Accessibility baseline: 18sp body text, 56dp primary buttons.
    textTheme: const TextTheme(
      bodyLarge: TextStyle(fontSize: 20, height: 1.5),
      bodyMedium: TextStyle(fontSize: 18, height: 1.5),
      titleLarge: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
      labelLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
    ).apply(bodyColor: p.text, displayColor: p.text),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: p.surface,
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
      labelTextStyle: WidgetStatePropertyAll(
        TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: p.text),
      ),
    ),
  );
}
