import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:currency_converter_v2/utils/colors.dart';

class UserChoiceProvider extends ChangeNotifier {
  bool _isDark = false;
  int _primaryColorIndex = 0;
  bool _isMultiMode = false;
  String _primaryCurrency = 'United States Dollar';
  late SharedPreferences _prefs;
  bool _prefsInitialized = false;

  bool get prefsInitialized => _prefsInitialized;
  bool get isDark => _isDark;
  Color get primaryColor => AppColors.primaryColors[_primaryColorIndex];
  bool get isMultiMode => _isMultiMode;
  String get primaryCurrency => _primaryCurrency;

  void setDarkMode(bool value) {
    _isDark = value;
    savePreferences('isDark', _isDark);
    notifyListeners();
  }

  void updatePrimaryColor(Color color) {
    _primaryColorIndex = AppColors.primaryColors.indexOf(color);
    savePreferences('primaryColorIndex', _primaryColorIndex);
    notifyListeners();
  }

  void setPrimaryCurrency(String currency) {
    _primaryCurrency = currency;
    savePreferences('primaryCurrency', _primaryCurrency);
    notifyListeners();
  }

  void setMultiMode(bool isMultiMode) {
    _isMultiMode = isMultiMode;
    savePreferences('isMultiMode', _isMultiMode);
    notifyListeners();
  }

  Future<void> initPrefs() async {
    _prefs = await SharedPreferences.getInstance();
    _isDark = _prefs.getBool('isDark') ?? false;
    _primaryColorIndex = _prefs.getInt('primaryColorIndex') ?? 0;
    _isMultiMode = _prefs.getBool('isMultiMode') ?? false;
    _primaryCurrency =
        _prefs.getString('primaryCurrency') ?? 'United States Dollar';
    _prefsInitialized = true;
    notifyListeners();
  }

  Future<void> savePreferences(String key, dynamic value) async {
    if (value is bool) {
      await _prefs.setBool(key, value);
    } else if (value is int) {
      await _prefs.setInt(key, value);
    } else if (value is String) {
      await _prefs.setString(key, value);
    }
  }
}
