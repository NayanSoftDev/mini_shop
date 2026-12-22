import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeProvider(this._prefs);

  final SharedPreferences _prefs;
  bool dark = false;

  Future<void> load() async {
    dark = _prefs.getBool('dark_theme') ?? false;
    notifyListeners();
  }

  Future<void> toggle() async {
    dark = !dark;
    await _prefs.setBool('dark_theme', dark);
    notifyListeners();
  }
}
