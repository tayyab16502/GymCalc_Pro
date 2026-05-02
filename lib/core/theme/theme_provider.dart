import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final initialThemeProvider = Provider<String>((ref) => 'Dark');

final themeProvider = StateNotifierProvider<ThemeNotifier, String>((ref) {
  return ThemeNotifier(ref.read(initialThemeProvider));
});

class ThemeNotifier extends StateNotifier<String> {
  ThemeNotifier(super.state);

  Future<void> setTheme(String theme) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('theme', theme);
    state = theme;
  }
}