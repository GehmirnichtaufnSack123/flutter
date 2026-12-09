import 'package:material_ui/material_ui.dart';

class SleepPalette extends ThemeExtension<SleepPalette> {
  const SleepPalette({
    required this.background,
    required this.surface,
    required this.surfaceRaised,
    required this.text,
    required this.textMuted,
    required this.accent,
    required this.violet,
    required this.success,
    required this.warning,
    required this.danger,
    required this.sleep,
    required this.awake,
    required this.bed,
  });

  final Color background;
  final Color surface;
  final Color surfaceRaised;
  final Color text;
  final Color textMuted;
  final Color accent;
  final Color violet;
  final Color success;
  final Color warning;
  final Color danger;
  final Color sleep;
  final Color awake;
  final Color bed;

  static const light = SleepPalette(
    background: Color(0xFFF7F4FA),
    surface: Color(0xFFFFFEFF),
    surfaceRaised: Color(0xFFF0EAF6),
    text: Color(0xFF2C2533),
    textMuted: Color(0xFF716879),
    accent: Color(0xFF7655A5),
    violet: Color(0xFF9B80C5),
    success: Color(0xFF357A51),
    warning: Color(0xFF926400),
    danger: Color(0xFFB63F4C),
    sleep: Color(0xFF8163B9),
    awake: Color(0xFFC8754B),
    bed: Color(0xFF796A86),
  );

  static const dark = SleepPalette(
    background: Color(0xFF0D0A14),
    surface: Color(0xFF191522),
    surfaceRaised: Color(0xFF241D30),
    text: Color(0xFFF0E6FF),
    textMuted: Color(0xFFB4A9C3),
    accent: Color(0xFFC5A7FF),
    violet: Color(0xFFE2C7FF),
    success: Color(0xFFA1D6B0),
    warning: Color(0xFFE7C58A),
    danger: Color(0xFFEFA5A5),
    sleep: Color(0xFFB49AF2),
    awake: Color(0xFFE5B58D),
    bed: Color(0xFF817092),
  );

  // Helle Standardpalette mit Lavendel-Akzenten.
  static const lavender = light;

  // Dunkle Palette für den Abendmodus.
  static const evening = dark;

  @override
  SleepPalette copyWith({
    Color? background,
    Color? surface,
    Color? surfaceRaised,
    Color? text,
    Color? textMuted,
    Color? accent,
    Color? violet,
    Color? success,
    Color? warning,
    Color? danger,
    Color? sleep,
    Color? awake,
    Color? bed,
  }) {
    return SleepPalette(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceRaised: surfaceRaised ?? this.surfaceRaised,
      text: text ?? this.text,
      textMuted: textMuted ?? this.textMuted,
      accent: accent ?? this.accent,
      violet: violet ?? this.violet,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
      sleep: sleep ?? this.sleep,
      awake: awake ?? this.awake,
      bed: bed ?? this.bed,
    );
  }

  @override
  SleepPalette lerp(covariant SleepPalette? other, double t) {
    if (other == null) return this;
    return SleepPalette(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceRaised: Color.lerp(surfaceRaised, other.surfaceRaised, t)!,
      text: Color.lerp(text, other.text, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      violet: Color.lerp(violet, other.violet, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      sleep: Color.lerp(sleep, other.sleep, t)!,
      awake: Color.lerp(awake, other.awake, t)!,
      bed: Color.lerp(bed, other.bed, t)!,
    );
  }
}

extension SleepThemeContext on BuildContext {
  SleepPalette get sleepPalette => Theme.of(this).extension<SleepPalette>()!;
}

ThemeData buildSleepTheme(Brightness brightness) {
  final palette = brightness == Brightness.dark
      ? SleepPalette.evening
      : SleepPalette.lavender;
  final scheme =
      ColorScheme.fromSeed(
        seedColor: palette.accent,
        brightness: brightness,
      ).copyWith(
        primary: palette.accent,
        onPrimary: brightness == Brightness.dark
            ? palette.background
            : Colors.white,
        secondary: palette.violet,
        surface: palette.surface,
        onSurface: palette.text,
        onSurfaceVariant: palette.textMuted,
        error: palette.danger,
        outline: palette.violet.withValues(alpha: 0.35),
      );
  final baseTextTheme = brightness == Brightness.dark
      ? ThemeData.dark().textTheme
      : ThemeData.light().textTheme;

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    extensions: [palette],
    scaffoldBackgroundColor: palette.background,
    appBarTheme: AppBarTheme(
      backgroundColor: palette.background,
      foregroundColor: palette.text,
      elevation: 0,
    ),
    drawerTheme: DrawerThemeData(backgroundColor: palette.surface),
    dialogTheme: DialogThemeData(
      backgroundColor: palette.surfaceRaised,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: palette.violet.withValues(alpha: 0.2)),
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: palette.background,
      hintStyle: TextStyle(color: palette.textMuted),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: palette.violet.withValues(alpha: 0.2)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: palette.violet.withValues(alpha: 0.2)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: palette.accent, width: 1.5),
      ),
    ),
    timePickerTheme: TimePickerThemeData(
      backgroundColor: palette.surfaceRaised,
      hourMinuteColor: palette.surface,
      hourMinuteTextColor: palette.accent,
      dialBackgroundColor: palette.surface,
      dialHandColor: palette.accent,
      entryModeIconColor: palette.accent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    textTheme: baseTextTheme.apply(
      bodyColor: palette.text,
      displayColor: palette.text,
    ),
  );
}
