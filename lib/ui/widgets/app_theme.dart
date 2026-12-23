import 'package:flutter/material.dart';

const borderColor = Color(0xFFA5D6A7);
final borderRadius = BorderRadius.circular(12);
const titleStyle = TextStyle(fontSize: 16, fontWeight: FontWeight.w600);

ThemeData buildAppTheme() {
  const side = BorderSide(color: borderColor);
  final shape = RoundedRectangleBorder(borderRadius: borderRadius);
  final input = OutlineInputBorder(borderRadius: borderRadius, borderSide: side);

  return ThemeData(
    fontFamily: 'Roboto',
    colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.green,
      foregroundColor: Colors.white,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        shape: shape,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.green,
        side: side,
        shape: shape,
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: Colors.white,
      selectedColor: const Color(0xFFDCEFDC),
      side: side,
      shape: shape,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: input,
      enabledBorder: input,
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: borderRadius, side: side),
    ),
    dialogTheme: DialogThemeData(
      shape: RoundedRectangleBorder(borderRadius: borderRadius),
      insetPadding: const EdgeInsets.all(24),
    ),
  );
}