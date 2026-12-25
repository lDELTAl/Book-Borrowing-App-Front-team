import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class AppTheme {
  // إعدادات الشكل العام الفاتح للتطبيق.
  static ThemeData lightTheme = ThemeData(
    // استخدام تصميم Material 3 الحديث.
    useMaterial3: true,
    // لون الخلفية الافتراضي للصفحات.
    scaffoldBackgroundColor: AppColors.background,
    // الألوان الرئيسية التي تستخدمها مكونات التطبيق.
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      secondary: AppColors.secondary,
      surface: AppColors.surface,
      error: AppColors.error,
    ),
    // الشكل الافتراضي لشريط العنوان.
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
    ),
    // الشكل الافتراضي للأزرار المرتفعة.
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.secondary,
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 50),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),
    // شكل حقول الإدخال، وإطارها قبل وأثناء الكتابة.
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE8DCD5)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: AppColors.secondary,
          width: 2,
        ),
      ),
    ),
  );
}
