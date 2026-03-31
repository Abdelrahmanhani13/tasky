import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

ThemeData lightTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.light,
  colorScheme: ColorScheme.light(
    primary: const Color(0xFF006C4F), // slightly darker green than accent
    primaryContainer: const Color(0xFFE8F5F0), // light green tint
    onPrimaryContainer: const Color(0xFF003822),
  ),
  scaffoldBackgroundColor: const Color(0xFFFAFAFA),
  appBarTheme: AppBarTheme(
    backgroundColor: Color(0xFFFAFAFA),
    elevation: 0, // modern flat look (optional: 1 or 2 if you prefer shadow)
    titleTextStyle: TextStyle(
      color: Colors.black87,
      fontSize: 20.sp,
      fontWeight: FontWeight.w500,
    ),
    centerTitle: true,
    iconTheme: IconThemeData(color: Colors.black87),
  ),

  textTheme: TextTheme(
    displaySmall: TextStyle(
      fontSize: 24.sp,
      fontWeight: FontWeight.w400,
      color: Color(0xFF1A1A1A),
    ),
    displayMedium: TextStyle(
      fontSize: 28.sp,
      fontWeight: FontWeight.w400,
      color: Color(0xFF111111),
    ),
    displayLarge: TextStyle(
      fontSize: 32.sp,
      fontWeight: FontWeight.w400,
      color: Color(0xFF0F0F0F),
    ),
    labelSmall: TextStyle(
      fontSize: 16.sp,
      color: Color(0xFF1A1A1A),
      fontWeight: FontWeight.w500,
    ),
    titleSmall: TextStyle(
      fontSize: 14.sp,
      color: Color(0xFF6B6B6B),
      fontWeight: FontWeight.w400,
    ),
    titleMedium: TextStyle(
      color: Color(0xFF8A8A8A),
      fontSize: 16.sp,
      fontWeight: FontWeight.w400,
      decoration: TextDecoration.lineThrough,
    ),
  ),

  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: const Color(0xFFF0F2F5), // very light gray-blue
    hintStyle: const TextStyle(color: Colors.black),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16.r),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16.r),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16.r),
      borderSide: const BorderSide(color: Color(0xFF006C4F), width: 1.5),
    ),
  ),

  checkboxTheme: CheckboxThemeData(
    fillColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.selected)) {
        return const Color(0xff15B86C);
      }
      return Colors.transparent;
    }),
    checkColor: WidgetStateProperty.all(Colors.white),
    side: const BorderSide(color: Color(0xffB0B0B0), width: 1.5),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4.r)),
  ),

  bottomNavigationBarTheme: BottomNavigationBarThemeData(
    backgroundColor: Color(0xffF6F7F9),
    type: BottomNavigationBarType.fixed,
    unselectedItemColor: Color(0xff3A4640),
    selectedItemColor: Color(0xff15B86C),
  ),
  splashFactory: NoSplash.splashFactory,

  popupMenuTheme: PopupMenuThemeData(
    color: Color(0xFFE8F5F0),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
    labelTextStyle: WidgetStateProperty.all(
      TextStyle(
        fontSize: 16.sp,
        fontWeight: FontWeight.w400,
        color: Colors.black,
      ),
    ),
  ),
);
