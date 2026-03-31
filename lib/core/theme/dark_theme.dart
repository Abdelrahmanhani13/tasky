import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

ThemeData darkTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  colorScheme: ColorScheme.dark(primaryContainer: Color(0xff282828)),
  scaffoldBackgroundColor: Color(0xff181818),
  appBarTheme: AppBarTheme(
    backgroundColor: Color(0xff181818),
    titleTextStyle: TextStyle(color: Colors.white, fontSize: 20.sp),
    centerTitle: true,
    iconTheme: IconThemeData(color: Colors.white),
  ),

  textTheme: TextTheme(
    displaySmall: TextStyle(
      fontSize: 24.sp,
      fontWeight: FontWeight.w400,
      color: Color(0xffFFFCFC),
    ),
    displayMedium: TextStyle(
      fontSize: 28.sp,
      fontWeight: FontWeight.w400,
      color: Color(0xffFFFFFF),
    ),
    displayLarge: TextStyle(
      fontSize: 32.sp,
      fontWeight: FontWeight.w400,
      color: Color(0xffFFFFFF),
    ),
    labelSmall: TextStyle(
      fontSize: 16.sp,
      color: Color(0xFFFFFCFC),
      fontWeight: FontWeight.w400,
    ),
    titleSmall: TextStyle(
      fontSize: 14.sp,
      color: Color(0xFFC6C6C6),
      fontWeight: FontWeight.w400,
    ),
    titleMedium: TextStyle(
      color: const Color(0xffA0A0A0),
      fontSize: 16.sp,
      fontWeight: FontWeight.w400,
      decoration: TextDecoration.lineThrough,
    ),
  ),

  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: Color(0xff282828),
    hintStyle: TextStyle(color: const Color(0xff6D6D6D)),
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
      borderSide: BorderSide.none,
    ),
  ),
  checkboxTheme: CheckboxThemeData(
    fillColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.selected)) {
        return const Color(0xff15B86C); // اللون الأساسي
      }
      return Colors.transparent;
    }),
    checkColor: WidgetStateProperty.all(Colors.white),
    side: const BorderSide(color: Color(0xff6D6D6D), width: 1.5),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4.r)),
  ),

  bottomNavigationBarTheme: BottomNavigationBarThemeData(
    backgroundColor: Color(0xff181818),
    type: BottomNavigationBarType.fixed,
    unselectedItemColor: Color(0xffC6C6C6),
    selectedItemColor: Color(0xff15B86C),
  ),
  splashFactory: NoSplash.splashFactory,

  popupMenuTheme: PopupMenuThemeData(
    color: Color(0xff282828),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
    labelTextStyle: WidgetStateProperty.all(
      TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w400),
    ),
  ),
  textButtonTheme: TextButtonThemeData(
    style: ButtonStyle(
      foregroundColor: WidgetStateProperty.all(Color(0xff15B86C)),
    ),
  ),
);
