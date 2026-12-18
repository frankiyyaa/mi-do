import 'package:flutter/material.dart';

const background = Color(0xff212121);
const panel = Color(0xff282828);
const accent = Color(0xffff9189);
const coral = Color(0xffcf474d);

final theme = ThemeData(
  brightness: Brightness.dark,
  colorScheme: const ColorScheme.dark(
    primary: accent,
    surface: panel,
    onSurface: Color(0xfffafafa),
  ),
  scaffoldBackgroundColor: background,
  appBarTheme: const AppBarTheme(
    backgroundColor: background,
    surfaceTintColor: Colors.transparent,
    centerTitle: false,
    iconTheme: IconThemeData(color: Colors.white70),
    scrolledUnderElevation: 0,
    titleTextStyle: TextStyle(
      fontSize: 19,
      fontWeight: FontWeight.w600,
      color: Colors.white,
    ),
  ),
  floatingActionButtonTheme: const FloatingActionButtonThemeData(
    backgroundColor: coral,
    foregroundColor: Colors.white,
    elevation: 2,
  ),
  snackBarTheme: const SnackBarThemeData(
    behavior: SnackBarBehavior.floating,
    backgroundColor: Color(0xff404040),
    contentTextStyle: TextStyle(color: Colors.white, fontSize: 16),
    actionTextColor: accent,
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: coral,
      foregroundColor: Colors.white,
      minimumSize: const Size(48, 48),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  ),
);
