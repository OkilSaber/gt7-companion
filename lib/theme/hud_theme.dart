import 'package:flutter/material.dart';

/// "Telemetry HUD" palette: near-black surfaces separated by hairlines, a
/// single lime accent reserved for actions/selection, and amber/red reserved
/// for departure urgency.
abstract final class Hud {
  static const background = Color(0xFF0B0C0D);
  static const surface = Color(0xFF141618);
  static const surfaceRaised = Color(0xFF1A1D1F);
  static const hairline = Color(0xFF1D2022);
  static const border = Color(0xFF23262A);
  static const borderStrong = Color(0xFF2A2D30);
  static const text = Color(0xFFE8EAE6);
  static const textSecondary = Color(0xFFAAADB0);
  static const muted = Color(0xFF7B8084);
  static const track = Color(0xFF24272A);

  static const accent = Color(0xFFC6FF3D);
  static const accentBorder = Color(0xFF3D4D16);
  static const onAccent = Color(0xFF0B0C0D);

  static const amber = Color(0xFFFFB23C);
  static const amberBorder = Color(0xFF5A4119);
  static const red = Color(0xFFFF5A3C);
  static const redBorder = Color(0xFF5A2419);

  static const headingFont = 'ChakraPetch';
  static const monoFont = 'JetBrainsMono';

  static const radiusS = 8.0;
  static const radiusM = 12.0;
  static const radiusL = 14.0;

  /// Screen gutter.
  static const gutter = 20.0;

  // ---- Type ---------------------------------------------------------------

  static TextStyle heading(double size, {Color color = text}) => TextStyle(
        fontFamily: headingFont,
        fontWeight: FontWeight.w600,
        fontSize: size,
        height: 1.15,
        letterSpacing: size * 0.02,
        color: color,
      );

  /// Small spaced caps label ("PIT BOARD · 13 DEC").
  static TextStyle label({Color color = muted, double size = 12}) => TextStyle(
        fontFamily: headingFont,
        fontWeight: FontWeight.w500,
        fontSize: size,
        letterSpacing: size * 0.12,
        color: color,
      );

  /// Numbers: monospaced with tabular figures so columns of prices align.
  static TextStyle mono(double size,
          {Color color = text, FontWeight weight = FontWeight.w500}) =>
      TextStyle(
        fontFamily: monoFont,
        fontSize: size,
        color: color,
        fontWeight: weight,
        // The bundled JetBrains Mono is a variable font: drive the weight
        // axis explicitly so the requested weight is actually rendered.
        fontVariations: [FontVariation.weight(weight.value.toDouble())],
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static const body = TextStyle(fontSize: 14, height: 1.25, color: text);
  static const sub = TextStyle(fontSize: 11.5, height: 1.3, color: muted);

  // ---- Urgency ------------------------------------------------------------

  /// Color for a car that stays [daysLeft] more days: red on the last day or
  /// with one day left, amber with two, neutral otherwise.
  static Color urgencyColor(int? daysLeft) {
    if (daysLeft == null) return muted;
    if (daysLeft <= 1) return red;
    if (daysLeft == 2) return amber;
    return muted;
  }

  static Color urgencyBorder(int? daysLeft) {
    if (daysLeft == null) return borderStrong;
    if (daysLeft <= 1) return redBorder;
    if (daysLeft == 2) return amberBorder;
    return borderStrong;
  }

  // ---- Motion -------------------------------------------------------------

  /// Short UI motion, collapsed to zero when the OS asks for reduced motion.
  static Duration motion(BuildContext context, [int ms = 180]) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false
          ? Duration.zero
          : Duration(milliseconds: ms);

  // ---- Theme --------------------------------------------------------------

  static ThemeData get theme {
    const scheme = ColorScheme.dark(
      primary: accent,
      onPrimary: onAccent,
      secondary: accent,
      onSecondary: onAccent,
      surface: background,
      onSurface: text,
      surfaceContainerHighest: surface,
      surfaceContainerHigh: surface,
      surfaceContainer: surface,
      surfaceContainerLow: surface,
      outline: border,
      outlineVariant: hairline,
      error: red,
      onError: onAccent,
    );
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      canvasColor: background,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.white.withValues(alpha: 0.03),
    );
    return base.copyWith(
      textTheme: base.textTheme.apply(bodyColor: text, displayColor: text),
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: text,
        titleTextStyle: heading(20),
      ),
      dividerTheme: const DividerThemeData(color: hairline, thickness: 1, space: 1),
      iconTheme: const IconThemeData(color: text, size: 22),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: accent),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? onAccent : muted,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? accent : track,
        ),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: surfaceRaised,
        contentTextStyle: TextStyle(color: text),
        behavior: SnackBarBehavior.floating,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: borderStrong,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: surfaceRaised,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusM),
          side: const BorderSide(color: border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        isDense: true,
        labelStyle: const TextStyle(color: muted),
        floatingLabelStyle: const TextStyle(color: muted),
        prefixIconColor: muted,
        suffixIconColor: muted,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusM),
          borderSide: const BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusM),
          borderSide: const BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusM),
          borderSide: const BorderSide(color: accentBorder),
        ),
      ),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: accent,
        selectionColor: Color(0x553D4D16),
        selectionHandleColor: accent,
      ),
    );
  }
}
