import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:currency_converter_v2/hive/currency_data.dart';
import 'package:currency_converter_v2/models/country.dart';
import 'package:currency_converter_v2/provider/currency_provider.dart';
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
  Future<void> initialize({String? primaryCurrencyCode, CurrencyProvider? currencyProvider}) async {
    if (_isInitialized) return;

    try {
      _box = await Hive.openBox<CurrencyData>(_boxName);
      _loadCurrencies();
      _isInitialized = true;
      
      // Add primary currency if provided and not already added
      if (primaryCurrencyCode != null && primaryCurrencyCode.isNotEmpty) {
        await _ensurePrimaryCurrencyExists(
          primaryCurrencyCode, 
          currencyProvider: currencyProvider,
        );
      }
      
      // Refresh existing currency data to ensure completeness
      if (currencyProvider != null) {
        await refreshCurrencyData(currencyProvider: currencyProvider);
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

  // Ensure primary currency exists in the collection
  Future<void> _ensurePrimaryCurrencyExists(String primaryCurrencyCode, {CurrencyProvider? currencyProvider}) async {
    // Check if primary currency is already added
    if (_myCurrencies.any((c) => c.currencyCode == primaryCurrencyCode)) {
      return; // Already exists
    }

    // Try to get currency info from CurrencyProvider first (if available)
    CurrencyData primaryCurrency;
    
    if (currencyProvider != null && currencyProvider.countries.isNotEmpty) {
      final country = currencyProvider.getCountryByCurrencyCode(primaryCurrencyCode);
      if (country != null) {
        // Use Country data from CurrencyProvider
        primaryCurrency = await _createCurrencyFromCountry(country);
      } else {
        // Fall back to API validation and static data
        primaryCurrency = await _createCurrencyFromCodeWithAPI(primaryCurrencyCode);
      }
    } else {
      // Fall back to API validation and static data
      primaryCurrency = await _createCurrencyFromCodeWithAPI(primaryCurrencyCode);
    }

    // Add the primary currency
    await addCurrency(primaryCurrency, isPrimary: true);
  }

  // Create currency data from Country object (matches existing countrytoCurrencyData method)
  Future<CurrencyData> _createCurrencyFromCountry(Country country) async {
    double? rate;
    
    try {
      if (country.currencyCode == 'USD') {
        rate = 1.0;
      } else {
        final result = await CurrencyConvertor.convertFromString(
          from: 'USD',
          to: country.currencyCode,
          amount: 1.0,
        );
        rate = result.convertedAmount;
      }
    } catch (e) {
      rate = null; // Rate will be updated later
    }

    return CurrencyData(
      countryName: country.name,
      currencyCode: country.currencyCode,
      currencyName: country.currencyName,
      currencySymbol: country.currencySymbol.isEmpty 
          ? country.currencyCode 
          : country.currencySymbol,
      flag: country.flag,
      currentRate: rate,
    );
  }

  // Create currency data using API validation and static fallback
  Future<CurrencyData> _createCurrencyFromCodeWithAPI(String currencyCode) async {
    double? rate;
    
    try {
      if (currencyCode == 'USD') {
        rate = 1.0;
      } else {
        final result = await CurrencyConvertor.convertFromString(
          from: 'USD',
          to: currencyCode,
          amount: 1.0,
        );
        rate = result.convertedAmount;
      }
    } catch (e) {
      rate = null; // Rate will be updated later
    }

    // Get currency info from static data
    final currencyInfo = _getCurrencyInfo(currencyCode);
    
    return CurrencyData(
      countryName: currencyInfo['countryName'] ?? 'Unknown',
      currencyCode: currencyCode,
      currencyName: currencyInfo['currencyName'] ?? currencyCode,
      currencySymbol: currencyInfo['currencySymbol'] ?? currencyCode,
      flag: currencyInfo['flag'] ?? '',
      currentRate: rate,
    );
  }

  // Get currency information for common currencies
  Map<String, String> _getCurrencyInfo(String currencyCode) {
    final commonCurrencies = {
      'USD': {
        'countryName': 'United States',
        'currencyName': 'United States Dollar',
        'currencySymbol': '\$',
        'flag': 'https://flagcdn.com/w320/us.png',
      },
      'EUR': {
        'countryName': 'European Union',
        'currencyName': 'Euro',
        'currencySymbol': '€',
        'flag': 'https://flagcdn.com/w320/eu.png',
      },
      'GBP': {
        'countryName': 'United Kingdom',
        'currencyName': 'British Pound Sterling',
        'currencySymbol': '£',
        'flag': 'https://flagcdn.com/w320/gb.png',
      },
      'JPY': {
        'countryName': 'Japan',
        'currencyName': 'Japanese Yen',
        'currencySymbol': '¥',
        'flag': 'https://flagcdn.com/w320/jp.png',
      },
      'CNY': {
        'countryName': 'China',
        'currencyName': 'Chinese Yuan',
        'currencySymbol': '¥',
        'flag': 'https://flagcdn.com/w320/cn.png',
      },
      'INR': {
        'countryName': 'India',
        'currencyName': 'Indian Rupee',
        'currencySymbol': '₹',
        'flag': 'https://flagcdn.com/w320/in.png',
      },
      'CAD': {
        'countryName': 'Canada',
        'currencyName': 'Canadian Dollar',
        'currencySymbol': 'C\$',
        'flag': 'https://flagcdn.com/w320/ca.png',
      },
      'AUD': {
        'countryName': 'Australia',
        'currencyName': 'Australian Dollar',
        'currencySymbol': 'A\$',
        'flag': 'https://flagcdn.com/w320/au.png',
      },
      'CHF': {
        'countryName': 'Switzerland',
        'currencyName': 'Swiss Franc',
        'currencySymbol': 'CHF',
        'flag': 'https://flagcdn.com/w320/ch.png',
      },
      'NPR': {
        'countryName': 'Nepal',
        'currencyName': 'Nepalese Rupee',
        'currencySymbol': '₨',
        'flag': 'https://flagcdn.com/w320/np.png',
      },
      'KRW': {
        'countryName': 'South Korea',
        'currencyName': 'South Korean Won',
        'currencySymbol': '₩',
        'flag': 'https://flagcdn.com/w320/kr.png',
      },
      'BRL': {
        'countryName': 'Brazil',
        'currencyName': 'Brazilian Real',
        'currencySymbol': 'R\$',
        'flag': 'https://flagcdn.com/w320/br.png',
      },
      'RUB': {
        'countryName': 'Russia',
        'currencyName': 'Russian Ruble',
        'currencySymbol': '₽',
        'flag': 'https://flagcdn.com/w320/ru.png',
      },
      'MXN': {
        'countryName': 'Mexico',
        'currencyName': 'Mexican Peso',
        'currencySymbol': '\$',
        'flag': 'https://flagcdn.com/w320/mx.png',
      },
      'SGD': {
        'countryName': 'Singapore',
        'currencyName': 'Singapore Dollar',
        'currencySymbol': 'S\$',
        'flag': 'https://flagcdn.com/w320/sg.png',
      },
      'NZD': {
        'countryName': 'New Zealand',
        'currencyName': 'New Zealand Dollar',
        'currencySymbol': 'NZ\$',
        'flag': 'https://flagcdn.com/w320/nz.png',
      },
      'ZAR': {
        'countryName': 'South Africa',
        'currencyName': 'South African Rand',
        'currencySymbol': 'R',
        'flag': 'https://flagcdn.com/w320/za.png',
      },
      'SEK': {
        'countryName': 'Sweden',
        'currencyName': 'Swedish Krona',
        'currencySymbol': 'kr',
        'flag': 'https://flagcdn.com/w320/se.png',
      },
      'NOK': {
        'countryName': 'Norway',
        'currencyName': 'Norwegian Krone',
        'currencySymbol': 'kr',
        'flag': 'https://flagcdn.com/w320/no.png',
      },
      'DKK': {
        'countryName': 'Denmark',
        'currencyName': 'Danish Krone',
        'currencySymbol': 'kr',
        'flag': 'https://flagcdn.com/w320/dk.png',
      },
      'PLN': {
        'countryName': 'Poland',
        'currencyName': 'Polish Złoty',
        'currencySymbol': 'zł',
        'flag': 'https://flagcdn.com/w320/pl.png',
      },
    };

    return commonCurrencies[currencyCode] ?? {
      'countryName': 'Unknown',
      'currencyName': currencyCode,
      'currencySymbol': currencyCode,
      'flag': '',
    };
  }

  // Add a new currency to the collection
  Future<bool> addCurrency(CurrencyData currency, {bool isPrimary = false}) async {
    if (_box == null) return false;

    try {
      // Check if currency already exists (but allow primary currency to be re-added)
      if (!isPrimary && _myCurrencies.any((c) => c.currencyCode == currency.currencyCode)) {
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
  Future<bool> removeCurrency(String currencyCode, {String? primaryCurrencyCode}) async {
    if (_box == null) return false;

    // Prevent deletion of primary currency
    if (primaryCurrencyCode != null && currencyCode == primaryCurrencyCode) {
      _error = 'Cannot remove primary currency. Change your primary currency in settings first.';
      notifyListeners();
      return false;
    }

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
      currencySymbol: country.currencySymbol.isEmpty
          ? country.currencyCode
          : country.currencySymbol,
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

        try {
          // Set rate for USD as 1.0, get rates for other currencies
          double newRate;
          if (currency.currencyCode == 'USD') {
            newRate = 1.0;
          } else {
            final result = await CurrencyConvertor.convertFromString(
              from: 'USD',
              to: currency.currencyCode,
              amount: 1.0,
            );
            newRate = result.convertedAmount;
          }

          // Update the currency with new rate
          final updatedCurrency = CurrencyData(
            countryName: currency.countryName,
            currencyCode: currency.currencyCode,
            currencyName: currency.currencyName,
            currencySymbol: currency.currencySymbol,
            flag: currency.flag,
            currentRate: newRate,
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

  // Check if a currency is the primary currency
  bool isPrimaryCurrency(String currencyCode, String? primaryCurrencyCode) {
    return primaryCurrencyCode != null && currencyCode == primaryCurrencyCode;
  }

  // Update primary currency (add if not exists, ensure it cannot be deleted)
  Future<void> updatePrimaryCurrency(String newPrimaryCurrencyCode, {CurrencyProvider? currencyProvider}) async {
    await _ensurePrimaryCurrencyExists(
      newPrimaryCurrencyCode, 
      currencyProvider: currencyProvider,
    );
  }

  // Get currency count
  int get currencyCount => _myCurrencies.length;

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Refresh currency data for currencies with missing information
  Future<void> refreshCurrencyData({CurrencyProvider? currencyProvider}) async {
    if (currencyProvider == null || currencyProvider.countries.isEmpty) {
      return;
    }

    bool hasUpdates = false;
    final updatedCurrencies = <CurrencyData>[];

    for (final currency in _myCurrencies) {
      // Check if currency is missing flag or has incomplete data
      if (currency.flag.isEmpty || currency.countryName == 'Unknown') {
        final country = currencyProvider.getCountryByCurrencyCode(currency.currencyCode);
        if (country != null) {
          // Create updated currency data with full country information
          final updatedCurrency = CurrencyData(
            countryName: country.name,
            currencyCode: currency.currencyCode,
            currencyName: country.currencyName,
            currencySymbol: country.currencySymbol.isEmpty 
                ? currency.currencySymbol 
                : country.currencySymbol,
            flag: country.flag,
            currentRate: currency.currentRate,
          );
          updatedCurrencies.add(updatedCurrency);
          hasUpdates = true;
        } else {
          updatedCurrencies.add(currency);
        }
      } else {
        updatedCurrencies.add(currency);
      }
    }

    if (hasUpdates) {
      // Clear existing data and save updated currencies
      await _box!.clear();
      for (final currency in updatedCurrencies) {
        await _box!.add(currency);
      }
      
      _myCurrencies = updatedCurrencies;
      notifyListeners();
    }
  }
}
