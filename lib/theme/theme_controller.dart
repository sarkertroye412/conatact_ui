import 'package:flutter/material.dart';

/// Simple app-wide theme controller so the Settings screen can flip
/// light/dark mode and have it reflected instantly in MaterialApp.
class ThemeController {
  ThemeController._();
  static final ThemeController instance = ThemeController._();

  final ValueNotifier<ThemeMode> themeMode = ValueNotifier(ThemeMode.light);

  void toggle(bool isDark) {
    themeMode.value = isDark ? ThemeMode.dark : ThemeMode.light;
  }
}
