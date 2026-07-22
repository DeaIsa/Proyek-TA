import 'package:flutter/material.dart';

/// Controller tema global (terang/gelap) berbasis ValueNotifier.
///
/// CARA PAKAI di main.dart:
///
/// ```dart
/// void main() {
///   runApp(const MyApp());
/// }
///
/// class MyApp extends StatelessWidget {
///   const MyApp({super.key});
///
///   @override
///   Widget build(BuildContext context) {
///     return ValueListenableBuilder<ThemeMode>(
///       valueListenable: ThemeController.instance.themeMode,
///       builder: (context, mode, _) {
///         return MaterialApp(
///           themeMode: mode,
///           theme: ThemeController.lightTheme,
///           darkTheme: ThemeController.darkTheme,
///           home: const DashboardPage(), // atau route awal kamu
///         );
///       },
///     );
///   }
/// }
/// ```
class ThemeController {
  ThemeController._();
  static final ThemeController instance = ThemeController._();

  /// Dengarkan/ubah nilai ini dari mana saja untuk ganti tema.
  final ValueNotifier<ThemeMode> themeMode = ValueNotifier(ThemeMode.light);

  bool get isDark => themeMode.value == ThemeMode.dark;

  void setDark(bool dark) {
    themeMode.value = dark ? ThemeMode.dark : ThemeMode.light;
  }

  void toggle() => setDark(!isDark);

  static const Color primaryBrand = Color(0xFF0A6847);
  static const Color primaryDark = Color(0xFF065F46);

  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: const Color(0xFFF8FAFC),
    cardColor: Colors.white,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primaryBrand,
      brightness: Brightness.light,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected) ? primaryBrand : null,
      ),
    ),
  );

  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: const Color(0xFF0B1120),
    cardColor: const Color(0xFF1E293B),
    colorScheme: ColorScheme.fromSeed(
      seedColor: primaryBrand,
      brightness: Brightness.dark,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected) ? primaryBrand : null,
      ),
    ),
  );
}