import 'package:flutter/material.dart';

// Warna utama modern
const Color kPrimaryColor = Color(0xFF2563EB); // Royal Blue
const Color kSecondaryColor = Color(0xFF0EA5E9); // Light Blue / Cyan aksen
const Color kOrangeColor = Color(0xFFF97316); // Orange untuk aksen belum selesai
const Color kBgColor = Color(0xFFF8FAFC); // Slate 50 (Sangat muda, clean)
const Color kSurfaceColor = Colors.white;

ThemeData appTheme = ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: kPrimaryColor,
    background: kBgColor,
    surface: kSurfaceColor,
  ),
  scaffoldBackgroundColor: kBgColor,
  useMaterial3: true,
  fontFamily: 'Inter', // Default fallback ke Roboto jika tidak ada pubspec, tapi kita asumsikan clean sans-serif
  appBarTheme: const AppBarTheme(
    backgroundColor: kPrimaryColor,
    foregroundColor: Colors.white,
    elevation: 0,
    centerTitle: true,
    scrolledUnderElevation: 0,
  ),
  cardTheme: CardThemeData(
    color: kSurfaceColor,
    elevation: 4,
    shadowColor: Colors.black.withOpacity(0.05),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    ),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: kPrimaryColor,
      foregroundColor: Colors.white,
      elevation: 0, // Flat design
      minimumSize: const Size(double.infinity, 54),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      textStyle: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
      ),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: const Color(0xFFF1F5F9), // Slate 100
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: kPrimaryColor, width: 2),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
  ),
);
