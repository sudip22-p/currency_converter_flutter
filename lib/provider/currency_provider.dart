import 'package:flutter/material.dart';
import 'package:paisa/paisa.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:currency_converter_v2/models/country.dart';

class CurrencyProvider extends ChangeNotifier {
  List<Country> _countries = [];
  bool _isLoading = false;
  double? _convertedAmount;
  String? _error;
  bool _isInitialized = false;

  List<Country> get countries => _countries;
  bool get isLoading => _isLoading;
  double? get convertedAmount => _convertedAmount;
  String? get error => _error;
  bool get isInitialized => _isInitialized;

  // Initialize the provider - call this when app starts
  Future<void> initialize() async {
    if (_isInitialized) return;
    
    await fetchCountries();
    await _preloadFlagImages();
    _isInitialized = true;
  }

  // fetch all countries
  Future<void> fetchCountries() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.get(
        Uri.parse(
          'https://restcountries.com/v3.1/all?fields=name,currencies,flags,cca2',
        ),
      );
      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        _countries = data
            .map((e) => Country.fromMap(e))
            .where((c) => c.currencyCode.isNotEmpty)
            .toList();

        // Sort countries alphabetically by currency name
        _countries.sort((a, b) => a.currencyName.compareTo(b.currencyName));
      }
    } catch (e) {
      _error = "Failed to load countries";
    }

    _isLoading = false;
    notifyListeners();
  }

  // Preload flag images to cache them
  Future<void> _preloadFlagImages() async {
    if (_countries.isEmpty) return;
    
    // Get unique flag URLs to avoid duplicates
    final uniqueFlags = <String>{};
    for (final country in _countries) {
      if (country.flag.isNotEmpty) {
        uniqueFlags.add(country.flag);
      }
    }

    // Preload images in batches to avoid overwhelming the network
    final batchSize = 10;
    final batches = <List<String>>[];
    final flagList = uniqueFlags.toList();
    
    for (int i = 0; i < flagList.length; i += batchSize) {
      batches.add(
        flagList.sublist(
          i, 
          i + batchSize > flagList.length ? flagList.length : i + batchSize
        )
      );
    }

    for (final batch in batches) {
      await Future.wait(
        batch.map((flagUrl) async {
          try {
            await http.get(Uri.parse(flagUrl));
          } catch (e) {
            // Ignore errors for individual flag images
          }
        }),
      );
      // Small delay between batches to be network-friendly
      await Future.delayed(Duration(milliseconds: 100));
    }
  }

  // Convert currency using paisa
  Future<void> convert(String from, String to, double amount) async {
    _isLoading = true;
    _convertedAmount = null;
    _error = null;
    notifyListeners();

    try {
      final result = await CurrencyConvertor.convertFromString(
        from: from,
        to: to,
        amount: amount,
      );

      _convertedAmount = result.convertedAmount;
      _error = null;
    } catch (e) {
      _error = "Conversion failed: ${e.toString()}";
      _convertedAmount = null;
    }

    _isLoading = false;
    notifyListeners();
  }

  // Clear conversion results
  void clearResults() {
    _convertedAmount = null;
    _error = null;
    notifyListeners();
  }

  String getCurrencySymbol(String currencyCode) {
    if (currencyCode.isEmpty || _countries.isEmpty) {
      return '\$';
    }

    try {
      final country = _countries.firstWhere(
        (c) => c.currencyCode == currencyCode,
      );
      return country.currencySymbol.isEmpty ? '\$' : country.currencySymbol;
    } catch (e) {
      // Return default symbol if currency not found
      return '\$';
    }
  }

  // Helper method to get a country by currency code
  Country? getCountryByCurrencyCode(String currencyCode) {
    if (currencyCode.isEmpty || _countries.isEmpty) {
      return null;
    }

    try {
      return _countries.firstWhere(
        (c) => c.currencyCode == currencyCode,
      );
    } catch (e) {
      return null;
    }
  }

  // Helper method to get currency name by currency code
  String getCurrencyName(String currencyCode) {
    final country = getCountryByCurrencyCode(currencyCode);
    return country?.currencyName ?? currencyCode;
  }
}
