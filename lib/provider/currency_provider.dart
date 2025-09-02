import 'package:flutter/material.dart';
import 'package:paisa/paisa.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:currency_converter_v2/models/country.dart';
import 'package:currency_converter_v2/services/offline_conversion_service.dart';
import 'package:currency_converter_v2/provider/my_currencies_provider.dart';
import 'package:currency_converter_v2/hive/currency_data.dart';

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
  Future<void> initialize({MyCurrenciesProvider? myCurrenciesProvider}) async {
    if (_isInitialized) return;

    try {
      await fetchCountries();
      await _preloadFlagImages();
    } catch (e) {
      // If fetch fails and we have stored currencies, create offline countries
      if (myCurrenciesProvider != null &&
          myCurrenciesProvider.myCurrencies.isNotEmpty) {
        _createOfflineCountriesList(myCurrenciesProvider.myCurrencies);
      }
    }

    _isInitialized = true;
  }

  // fetch all countries
  Future<void> fetchCountries() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Set a timeout for the request to quickly detect offline status
      final response = await http
          .get(
            Uri.parse(
              'https://restcountries.com/v3.1/all?fields=name,currencies,flags,cca2',
            ),
          )
          .timeout(
            const Duration(seconds: 5),
            onTimeout: () {
              throw Exception(
                'Connection timed out. Check your internet connection.',
              );
            },
          );

      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        _countries = data
            .map((e) => Country.fromMap(e))
            .where((c) => c.currencyCode.isNotEmpty)
            .toList();

        // Sort countries alphabetically by currency name
        _countries.sort((a, b) => a.currencyName.compareTo(b.currencyName));
        _error = null; // Clear any previous errors
      } else {
        throw Exception(
          'Failed to load countries (HTTP ${response.statusCode})',
        );
      }
    } catch (e) {
      _error = "Failed to load countries: ${e.toString().split(':').first}";
      // We don't populate _countries here, as we'll handle that in initialize()
      // with stored data if available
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
          i + batchSize > flagList.length ? flagList.length : i + batchSize,
        ),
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

  // Convert currency using paisa with offline fallback
  Future<void> convert(
    String from,
    String to,
    double amount, {
    MyCurrenciesProvider? myCurrenciesProvider,
  }) async {
    _isLoading = true;
    _convertedAmount = null;
    _error = null;
    notifyListeners();

    // Check if we should go directly to offline conversion
    bool useOffline = false;
    if (_error != null &&
        (_error!.contains("Failed to load") ||
            _error!.contains("Using offline data"))) {
      useOffline = true;
    }

    try {
      if (!useOffline) {
        // Try online conversion first with timeout
        final result =
            await CurrencyConvertor.convertFromString(
              from: from,
              to: to,
              amount: amount,
            ).timeout(
              const Duration(seconds: 5),
              onTimeout: () {
                throw Exception(
                  'Connection timed out. Check your internet connection.',
                );
              },
            );

        _convertedAmount = result.convertedAmount;
        _error = null;
      } else {
        throw Exception('Using offline conversion');
      }
    } catch (e) {
      // If online conversion fails, try offline conversion
      if (myCurrenciesProvider != null) {
        final availableCurrencies = myCurrenciesProvider.myCurrencies;

        if (OfflineConversionService.canConvertOffline(
          from: from,
          to: to,
          availableCurrencies: availableCurrencies,
        )) {
          final offlineResult = OfflineConversionService.convertOffline(
            from: from,
            to: to,
            amount: amount,
            availableCurrencies: availableCurrencies,
          );

          if (offlineResult != null && offlineResult.error == null) {
            _convertedAmount = offlineResult.convertedAmount;
            _error = "Offline conversion (using saved rates)";
          } else {
            _error =
                "Conversion failed: ${offlineResult?.error ?? 'Unknown offline error'}";
            _convertedAmount = null;
          }
        } else {
          _error = "Conversion failed: Currency not saved for offline use";
          _convertedAmount = null;
        }
      } else {
        _error = "Conversion failed: ${e.toString().split(':').first}";
        _convertedAmount = null;
      }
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
      return _countries.firstWhere((c) => c.currencyCode == currencyCode);
    } catch (e) {
      return null;
    }
  }

  // Helper method to get currency name by currency code
  String getCurrencyName(String currencyCode) {
    final country = getCountryByCurrencyCode(currencyCode);
    return country?.currencyName ?? currencyCode;
  }

  // Get filtered countries list based on offline availability
  List<Country> getAvailableCountries({
    MyCurrenciesProvider? myCurrenciesProvider,
    bool forceOfflineMode = false,
  }) {
    if (_countries.isEmpty) return [];

    // If no saved currencies provider, return all countries (online mode)
    if (myCurrenciesProvider == null ||
        (!forceOfflineMode && myCurrenciesProvider.myCurrencies.isEmpty)) {
      return _countries;
    }

    // In offline mode or when forced, filter to only saved currencies
    if (forceOfflineMode || _shouldFilterToOfflineOnly(myCurrenciesProvider)) {
      final availableCurrencies =
          OfflineConversionService.getOfflineCapableCurrencies(
            myCurrenciesProvider.myCurrencies,
          );
      final availableCurrencyCodes = availableCurrencies
          .map((c) => c.currencyCode)
          .toSet();

      // Filter countries to only include those with saved currencies
      final filteredCountries = _countries
          .where(
            (country) => availableCurrencyCodes.contains(country.currencyCode),
          )
          .toList();

      // If no saved currencies match, return all countries to avoid empty dropdown
      return filteredCountries.isNotEmpty ? filteredCountries : _countries;
    }

    // For normal mode, prioritize saved currencies by putting them first
    if (myCurrenciesProvider.myCurrencies.isNotEmpty) {
      final availableCurrencies =
          OfflineConversionService.getOfflineCapableCurrencies(
            myCurrenciesProvider.myCurrencies,
          );
      final availableCurrencyCodes = availableCurrencies
          .map((c) => c.currencyCode)
          .toSet();

      final savedCountries = <Country>[];
      final otherCountries = <Country>[];

      for (final country in _countries) {
        if (availableCurrencyCodes.contains(country.currencyCode)) {
          savedCountries.add(country);
        } else {
          otherCountries.add(country);
        }
      }

      // Return saved currencies first, then others
      return [...savedCountries, ...otherCountries];
    }

    return _countries;
  }

  // Check if a specific currency is available for offline conversion
  bool isCurrencyAvailableOffline(
    String currencyCode, {
    MyCurrenciesProvider? myCurrenciesProvider,
  }) {
    if (myCurrenciesProvider == null) return false;

    final availableCurrencies =
        OfflineConversionService.getOfflineCapableCurrencies(
          myCurrenciesProvider.myCurrencies,
        );

    return availableCurrencies.any((c) => c.currencyCode == currencyCode);
  }

  // Helper method to determine if we should filter to offline-only currencies
  bool _shouldFilterToOfflineOnly(MyCurrenciesProvider myCurrenciesProvider) {
    // If we've got an error loading countries, we're likely offline
    if (_error != null && _error!.contains("Failed to load countries")) {
      return true;
    }

    // Also check if we're using offline data
    if (_countries.isNotEmpty &&
        _error != null &&
        _error!.contains("Using offline data")) {
      return true;
    }

    return false;
  }

  // Check if we should use offline mode (can be expanded later with connectivity check)
  bool shouldUseOfflineMode({MyCurrenciesProvider? myCurrenciesProvider}) {
    if (myCurrenciesProvider == null) return false;

    // For now, we'll determine offline mode based on whether we have saved currencies
    // This can be enhanced later with actual connectivity checking
    return myCurrenciesProvider.myCurrencies.isNotEmpty;
  }

  // Check if the app is currently in offline mode
  bool isInOfflineMode() {
    return _error != null &&
        (_error!.contains("Failed to load") ||
            _error!.contains("Using offline data") ||
            _error!.contains("Connection timed out") ||
            _error!.contains("Offline conversion"));
  }

  // Create a list of Country objects from stored CurrencyData for offline use
  void _createOfflineCountriesList(List<CurrencyData> storedCurrencies) {
    if (storedCurrencies.isEmpty) return;

    // Clear loading state before processing
    _isLoading = false;

    // Filter to only include currencies with valid rates for offline use
    final usableCurrencies = storedCurrencies
        .where((currency) => currency.currentRate != null)
        .toList();

    if (usableCurrencies.isEmpty) {
      _error = "No currencies with valid exchange rates found for offline use.";
      notifyListeners();
      return;
    }

    _countries = usableCurrencies
        .map(
          (currency) => Country(
            code: currency.currencyCode.substring(
              0,
              2,
            ), // Use first 2 letters of currency code as country code
            name: currency.countryName,
            currencyCode: currency.currencyCode,
            currencyName: currency.currencyName,
            currencySymbol: currency.currencySymbol,
            flag: currency.flag,
          ),
        )
        .toList();

    // Sort by currency name to maintain consistent ordering
    _countries.sort((a, b) => a.currencyName.compareTo(b.currencyName));

    _error =
        "Using offline data. Connect to the internet to see all currencies.";
    _isInitialized = true; // Mark as initialized so app can proceed
    notifyListeners();
  }

  // Public method to create countries list from stored currencies for offline use
  // This method should only be called outside of build methods or inside post-frame callbacks
  Future<void> createOfflineCountriesList(
    List<CurrencyData> storedCurrencies,
  ) async {
    // Slight delay to ensure we're not in the build phase anymore
    await Future.delayed(Duration.zero);
    _createOfflineCountriesList(storedCurrencies);
  }
}
