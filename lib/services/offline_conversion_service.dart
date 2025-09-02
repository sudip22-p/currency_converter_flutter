import 'package:currency_converter_v2/hive/currency_data.dart';

class OfflineConversionResult {
  final double convertedAmount;
  final bool isOffline;
  final String? error;

  OfflineConversionResult({
    required this.convertedAmount,
    this.isOffline = false,
    this.error,
  });
}

class OfflineConversionService {
  // Convert between two currencies using stored Hive data
  static OfflineConversionResult? convertOffline({
    required String from,
    required String to,
    required double amount,
    required List<CurrencyData> availableCurrencies,
  }) {
    try {
      // Find the source and target currencies in our stored data
      final fromCurrency = availableCurrencies.firstWhere(
        (currency) => currency.currencyCode == from,
        orElse: () => throw Exception('Source currency $from not found in saved currencies'),
      );
      
      final toCurrency = availableCurrencies.firstWhere(
        (currency) => currency.currencyCode == to,
        orElse: () => throw Exception('Target currency $to not found in saved currencies'),
      );

      // Check if both currencies have valid rates
      if (fromCurrency.currentRate == null || toCurrency.currentRate == null) {
        return OfflineConversionResult(
          convertedAmount: 0.0,
          isOffline: true,
          error: 'Exchange rates not available for offline conversion',
        );
      }

      // Convert via USD (all rates are stored relative to USD)
      // Formula: amount * (toRate / fromRate)
      final fromRate = fromCurrency.currentRate!;
      final toRate = toCurrency.currentRate!;
      
      double convertedAmount;
      
      if (from == 'USD') {
        // Converting from USD
        convertedAmount = amount * toRate;
      } else if (to == 'USD') {
        // Converting to USD
        convertedAmount = amount / fromRate;
      } else {
        // Converting between two non-USD currencies
        // First convert to USD, then to target currency
        final usdAmount = amount / fromRate;
        convertedAmount = usdAmount * toRate;
      }

      return OfflineConversionResult(
        convertedAmount: convertedAmount,
        isOffline: true,
      );
    } catch (e) {
      return OfflineConversionResult(
        convertedAmount: 0.0,
        isOffline: true,
        error: e.toString(),
      );
    }
  }

  // Check if offline conversion is possible for given currencies
  static bool canConvertOffline({
    required String from,
    required String to,
    required List<CurrencyData> availableCurrencies,
  }) {
    try {
      final fromCurrency = availableCurrencies.firstWhere(
        (currency) => currency.currencyCode == from,
      );
      
      final toCurrency = availableCurrencies.firstWhere(
        (currency) => currency.currencyCode == to,
      );

      return fromCurrency.currentRate != null && toCurrency.currentRate != null;
    } catch (e) {
      return false;
    }
  }

  // Get all currencies that can be used for offline conversion
  static List<CurrencyData> getOfflineCapableCurrencies(List<CurrencyData> allCurrencies) {
    return allCurrencies.where((currency) => currency.currentRate != null).toList();
  }
}
