import 'package:flutter/material.dart';
import 'package:tasky/core/services/prefs_service.dart';

class ThemeController {
  static final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(
    ThemeMode.dark,
  );

  void init() {
    bool result = PrefsService().getBool('theme') ?? true;
    themeNotifier.value = result ? ThemeMode.dark : ThemeMode.light;
  }

  static Future<void> toggleTheme() async {
    if (themeNotifier.value == ThemeMode.dark) {
      themeNotifier.value = ThemeMode.light;
      await PrefsService().setBool('theme', false);
    } else {
      themeNotifier.value = ThemeMode.dark;
      await PrefsService().setBool('theme', true);
    }
  }
}
