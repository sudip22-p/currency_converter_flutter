import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:currency_converter_v2/hive/currency_data.dart';
import 'package:currency_converter_v2/models/country.dart';
import 'package:paisa/paisa.dart';

class MyCurrenciesProvider extends ChangeNotifier {
  static const String _boxName = 'myCurrencies';
  Box<CurrencyData>? _box;
  bool _isInitialized = false;
  bool _isLoading = false;
  String? _error;

  List<CurrencyData> _myCurrencies = [];
  
  bool get isInitialized => _isInitialized;
  bool get isLoading => _isLoading;
  String? get error => _error;
  List<CurrencyData> get myCurrencies => _myCurrencies;

  // Initialize the Hive box
  Future<void> initialize() async {
    if (_isInitialized) return;
    
    try {
      _box = await Hive.openBox<CurrencyData>(_boxName);
      _loadCurrencies();
      _isInitialized = true;
      
      // Add default currencies if box is empty
      if (_myCurrencies.isEmpty) {
        await _addDefaultCurrencies();
      }
    } catch (e) {
      _error = 'Failed to initialize currency storage: $e';
    }
    notifyListeners();
  }

  // Load currencies from Hive box
  void _loadCurrencies() {
    if (_box == null) return;
    
    _myCurrencies = _box!.values.toList();
    notifyListeners();
  }

  // Add default currencies (USD, EUR, GBP, JPY)
  Future<void> _addDefaultCurrencies() async {
    final defaultCurrencies = [
      CurrencyData(
        countryName: 'United States',
        currencyCode: 'USD',
        currencyName: 'United States Dollar',
        currencySymbol: '\$',
        flag: 'https://flagcdn.com/w320/us.png',
        currentRate: 1.0,
      ),
      CurrencyData(
        countryName: 'European Union',
        currencyCode: 'EUR',
        currencyName: 'Euro',
        currencySymbol: '€',
        flag: 'https://flagcdn.com/w320/eu.png',
        currentRate: 0.86,
      ),
      CurrencyData(
        countryName: 'United Kingdom',
        currencyCode: 'GBP',
        currencyName: 'British Pound Sterling',
        currencySymbol: '£',
        flag: 'https://flagcdn.com/w320/gb.png',
        currentRate: 0.74,
      ),
      CurrencyData(
        countryName: 'Japan',
        currencyCode: 'JPY',
        currencyName: 'Japanese Yen',
        currencySymbol: '¥',
        flag: 'https://flagcdn.com/w320/jp.png',
        currentRate: 147.52,
      ),
    ];

    for (final currency in defaultCurrencies) {
      await addCurrency(currency);
    }
  }

  // Add a new currency to the collection
  Future<bool> addCurrency(CurrencyData currency) async {
    if (_box == null) return false;

    try {
      // Check if currency already exists
      if (_myCurrencies.any((c) => c.currencyCode == currency.currencyCode)) {
        _error = 'Currency ${currency.currencyCode} is already added';
        notifyListeners();
        return false;
      }

      // Add to Hive box
      await _box!.add(currency);
      
      // Update local list
      _myCurrencies.add(currency);
      _error = null;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to add currency: $e';
      notifyListeners();
      return false;
    }
  }

  // Remove a currency from the collection
  Future<bool> removeCurrency(String currencyCode) async {
    if (_box == null) return false;

    try {
      // Find the currency in Hive box
      final key = _box!.keys.firstWhere(
        (k) => _box!.get(k)?.currencyCode == currencyCode,
        orElse: () => null,
      );

      if (key != null) {
        await _box!.delete(key);
        _myCurrencies.removeWhere((c) => c.currencyCode == currencyCode);
        _error = null;
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      _error = 'Failed to remove currency: $e';
      notifyListeners();
      return false;
    }
  }

  // Convert Country model to CurrencyData
  CurrencyData countrytoCurrencyData(Country country) {
    return CurrencyData(
      countryName: country.name,
      currencyCode: country.currencyCode,
      currencyName: country.currencyName,
      currencySymbol: country.currencySymbol.isEmpty ? country.currencyCode : country.currencySymbol,
      flag: country.flag,
      currentRate: null, // Will be updated when rates are fetched
    );
  }

  // Add currency from Country model
  Future<bool> addCurrencyFromCountry(Country country) async {
    final currencyData = countrytoCurrencyData(country);
    
    // Try to get current rate
    try {
      _isLoading = true;
      notifyListeners();
      
      final result = await CurrencyConvertor.convertFromString(
        from: 'USD',
        to: country.currencyCode,
        amount: 1.0,
      );
      
      final currencyWithRate = CurrencyData(
        countryName: currencyData.countryName,
        currencyCode: currencyData.currencyCode,
        currencyName: currencyData.currencyName,
        currencySymbol: currencyData.currencySymbol,
        flag: currencyData.flag,
        currentRate: result.convertedAmount,
      );
      
      _isLoading = false;
      return await addCurrency(currencyWithRate);
    } catch (e) {
      _isLoading = false;
      // Add without rate if conversion fails
      return await addCurrency(currencyData);
    }
  }

  // Update exchange rates for all currencies
  Future<void> updateAllRates() async {
    if (_myCurrencies.isEmpty) return;

    _isLoading = true;
    notifyListeners();

    try {
      for (int i = 0; i < _myCurrencies.length; i++) {
        final currency = _myCurrencies[i];
        
        if (currency.currencyCode == 'USD') {
          // USD is always 1.0
          continue;
        }

        try {
          final result = await CurrencyConvertor.convertFromString(
            from: 'USD',
            to: currency.currencyCode,
            amount: 1.0,
          );

          // Update the currency with new rate
          final updatedCurrency = CurrencyData(
            countryName: currency.countryName,
            currencyCode: currency.currencyCode,
            currencyName: currency.currencyName,
            currencySymbol: currency.currencySymbol,
            flag: currency.flag,
            currentRate: result.convertedAmount,
          );

          // Update in Hive
          final key = _box!.keys.firstWhere(
            (k) => _box!.get(k)?.currencyCode == currency.currencyCode,
            orElse: () => null,
          );

          if (key != null) {
            await _box!.put(key, updatedCurrency);
            _myCurrencies[i] = updatedCurrency;
          }
        } catch (e) {
          // Skip this currency if conversion fails
          continue;
        }
      }

      _error = null;
    } catch (e) {
      _error = 'Failed to update rates: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  // Check if a currency is already added
  bool isCurrencyAdded(String currencyCode) {
    return _myCurrencies.any((c) => c.currencyCode == currencyCode);
  }

  // Get currency count
  int get currencyCount => _myCurrencies.length;

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
