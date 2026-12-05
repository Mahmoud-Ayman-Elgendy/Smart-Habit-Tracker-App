import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  bool _darkMode = false;
  String _userName = '';

  bool get darkMode => _darkMode;
  String get userName => _userName;

  Future<void> load() async {
    _darkMode = await _prefs.getBool('darkMode') ?? false;
    _userName = await _prefs.getString('userName') ?? '';
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    _darkMode = value;
    notifyListeners();
    await _prefs.setBool('darkMode', value);
  }

  Future<void> setUserName(String value) async {
    _userName = value;
    notifyListeners();
    await _prefs.setString('userName', value);
  }
}
