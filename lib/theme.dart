import 'package:flutter/material.dart';

@immutable
class TracePalette extends ThemeExtension<TracePalette> {
  const TracePalette({
    required this.background,
    required this.ink,
    required this.gridLine,
    required this.accent,
    required this.muted,
    required this.locked,
    required this.blocked,
    required this.blockedHatch,
    required this.surface,
    required this.starFilled,
  });

  final Color background;
  final Color ink;
  final Color gridLine;
  final Color accent;
  final Color muted;
  final Color locked;
  final Color blocked;
  final Color blockedHatch;
  final Color surface;
  final Color starFilled;

  static const light = TracePalette(
    background: Color(0xFFFAFAF8),
    ink: Color(0xFF1A1A1A),
    gridLine: Color(0xFFE8E8E6),
    accent: Color(0xFFE85D4C),
    muted: Color(0xFF9A9A96),
    locked: Color(0xFFD4D4D0),
    blocked: Color(0xFF1A1A1A),
    blockedHatch: Color(0xFF3A3A3A),
    surface: Color(0xFFFFFFFF),
    starFilled: Color(0xFFE8A317),
  );

  static const dark = TracePalette(
    background: Color(0xFF141414),
    ink: Color(0xFFF2F2F0),
    gridLine: Color(0xFF2A2A28),
    accent: Color(0xFFE85D4C),
    muted: Color(0xFF7A7A76),
    locked: Color(0xFF3A3A38),
    blocked: Color(0xFFF2F2F0),
    blockedHatch: Color(0xFF8A8A86),
    surface: Color(0xFF1E1E1E),
    starFilled: Color(0xFFE8A317),
  );

  @override
  TracePalette copyWith({
    Color? background,
    Color? ink,
    Color? gridLine,
    Color? accent,
    Color? muted,
    Color? locked,
    Color? blocked,
    Color? blockedHatch,
    Color? surface,
    Color? starFilled,
  }) {
    return TracePalette(
      background: background ?? this.background,
      ink: ink ?? this.ink,
      gridLine: gridLine ?? this.gridLine,
      accent: accent ?? this.accent,
      muted: muted ?? this.muted,
      locked: locked ?? this.locked,
      blocked: blocked ?? this.blocked,
      blockedHatch: blockedHatch ?? this.blockedHatch,
      surface: surface ?? this.surface,
      starFilled: starFilled ?? this.starFilled,
    );
  }

  @override
  TracePalette lerp(ThemeExtension<TracePalette>? other, double t) {
    if (other is! TracePalette) return this;
    return TracePalette(
      background: Color.lerp(background, other.background, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      gridLine: Color.lerp(gridLine, other.gridLine, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      locked: Color.lerp(locked, other.locked, t)!,
      blocked: Color.lerp(blocked, other.blocked, t)!,
      blockedHatch: Color.lerp(blockedHatch, other.blockedHatch, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      starFilled: Color.lerp(starFilled, other.starFilled, t)!,
    );
  }
}

extension TraceThemeContext on BuildContext {
  TracePalette get trace => Theme.of(this).extension<TracePalette>()!;
}

ThemeData buildTraceTheme({required bool dark}) {
  final palette = dark ? TracePalette.dark : TracePalette.light;
  final textTheme = (dark ? ThemeData.dark() : ThemeData.light())
      .textTheme
      .apply(fontFamily: 'Outfit');

  return ThemeData(
    useMaterial3: true,
    brightness: dark ? Brightness.dark : Brightness.light,
    scaffoldBackgroundColor: palette.background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: palette.accent,
      brightness: dark ? Brightness.dark : Brightness.light,
      surface: palette.background,
    ),
    textTheme: textTheme.apply(bodyColor: palette.ink, displayColor: palette.ink),
    iconTheme: IconThemeData(color: palette.ink, size: 22),
    appBarTheme: AppBarTheme(
      backgroundColor: palette.background,
      foregroundColor: palette.ink,
      elevation: 0,
    ),
    extensions: [palette],
  );
}

