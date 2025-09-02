import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:currency_converter_v2/utils/colors.dart';

class UserChoiceProvider extends ChangeNotifier {
  bool _isDark = false;
  String _primaryColorKey = 'Blue';
  bool _isMultiMode = false;
  String _primaryCurrency = 'USD';
  final String _defaultBaseCurrency = 'USD';
  late SharedPreferences _prefs;
  bool _prefsInitialized = false;

  // Callback to notify when primary currency changes
  Function(String)? _onPrimaryCurrencyChanged;

  bool get prefsInitialized => _prefsInitialized;
  bool get isDark => _isDark;
  bool get isMultiMode => _isMultiMode;
  String get primaryCurrency => _primaryCurrency;
  String get defaultBaseCurrency => _defaultBaseCurrency;
  String get primaryColorKey => _primaryColorKey;
  Map<String, Color> get primaryColors => AppColors.primaryColors;

  // Set callback for primary currency changes
  void setOnPrimaryCurrencyChanged(Function(String) callback) {
    _onPrimaryCurrencyChanged = callback;
  }

  void setDarkMode(bool value) {
    _isDark = value;
    savePreferences('isDark', _isDark);
    notifyListeners();
  }

  void updatePrimaryColor(String colorKey) {
    _primaryColorKey = colorKey;
    savePreferences('primaryColorKey', _primaryColorKey);
    notifyListeners();
  }

  void setPrimaryCurrency(String currency) {
    _primaryCurrency = currency;
    savePreferences('primaryCurrency', _primaryCurrency);
    
    // Notify callback about primary currency change
    if (_onPrimaryCurrencyChanged != null) {
      _onPrimaryCurrencyChanged!(currency);
    }
    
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
    _primaryColorKey = _prefs.getString('primaryColorKey') ?? 'Blue';
    _isMultiMode = _prefs.getBool('isMultiMode') ?? false;
    _primaryCurrency = _prefs.getString('primaryCurrency') ?? 'USD';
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

  // Get currency name for display
  String getCurrencyDisplayName(List<dynamic> countries) {
    if (countries.isEmpty) return _primaryCurrency;

    final country = countries.cast().firstWhere(
      (c) => c.currencyCode == _primaryCurrency,
      orElse: () => null,
    );
    return country?.currencyName ?? _primaryCurrency;
  }
}
