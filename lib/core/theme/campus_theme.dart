import 'package:flutter/material.dart';

const campusTeal = Color(0xFF00675D);
const campusDeepTeal = Color(0xFF005A51);
const campusMint = Color(0xFFD9EDE7);
const campusInk = Color(0xFF11182B);
const campusMuted = Color(0xFF505967);
const campusCanvas = Color(0xFFF2F4F7);
const campusBorder = Color(0xFFD8DDE4);
const campusSurface = Color(0xFFFBFCFD);

ThemeData campusTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: campusTeal,
    primary: campusTeal,
    onPrimary: Colors.white,
    primaryContainer: campusMint,
    onPrimaryContainer: campusDeepTeal,
    surface: campusCanvas,
    onSurface: campusInk,
    onSurfaceVariant: campusMuted,
    outlineVariant: campusBorder,
  );
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(9),
    borderSide: const BorderSide(color: campusBorder),
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: campusCanvas,
    appBarTheme: const AppBarTheme(
      backgroundColor: campusCanvas,
      foregroundColor: campusInk,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      toolbarHeight: 64,
      titleSpacing: 20,
      titleTextStyle: TextStyle(
        color: campusInk,
        fontSize: 20,
        fontWeight: FontWeight.w800,
      ),
    ),
    cardTheme: CardThemeData(
      color: campusSurface,
      margin: EdgeInsets.zero,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(11),
        side: const BorderSide(color: campusBorder),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: campusSurface,
      surfaceTintColor: Colors.transparent,
      indicatorColor: Colors.transparent,
      height: 60,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontSize: 11,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w500,
          color: states.contains(WidgetState.selected) ? campusTeal : campusInk,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          size: 22,
          color: states.contains(WidgetState.selected) ? campusTeal : campusInk,
        ),
      ),
    ),
    listTileTheme: const ListTileThemeData(
      iconColor: campusMuted,
      minTileHeight: 51,
      titleTextStyle: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: campusInk,
      ),
      subtitleTextStyle: TextStyle(fontSize: 13, color: campusMuted),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: campusSurface,
      border: border,
      enabledBorder: border,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    ),
    dividerTheme: const DividerThemeData(color: campusBorder),
  );
}
