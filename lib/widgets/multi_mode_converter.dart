import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';
import 'package:provider/provider.dart';
import 'package:currency_converter_v2/provider/user_choice_provider.dart';
import 'package:currency_converter_v2/provider/my_currencies_provider.dart';
import 'package:currency_converter_v2/provider/currency_provider.dart';
import 'package:currency_converter_v2/hive/currency_data.dart';
import 'package:currency_converter_v2/widgets/currency_drop_down.dart';
import 'package:currency_converter_v2/widgets/currency_loading_screen.dart';
import 'package:currency_converter_v2/services/offline_conversion_service.dart';
import 'package:paisa/paisa.dart';

class MultiModeConverter extends StatefulWidget {
  const MultiModeConverter({super.key});

  @override
  State<MultiModeConverter> createState() => _MultiModeConverterState();
}

class _MultiModeConverterState extends State<MultiModeConverter> {
  String convertFrom = '';
  bool isConverting = false;
  bool isResultAvailable = false;
  double amount = 0.0;
  String amountSymbol = '';
  List<ConversionResult> conversionResults = [];

  @override
  void initState() {
    super.initState();
    final userChoiceProvider = context.read<UserChoiceProvider>();
    convertFrom = userChoiceProvider.primaryCurrency;

    // Initialize with primary currency symbol
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final currencyProvider = context.read<CurrencyProvider>();
      if (currencyProvider.countries.isNotEmpty) {
        setState(() {
          amountSymbol = currencyProvider.getCurrencySymbol(convertFrom);
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<MyCurrenciesProvider, CurrencyProvider>(
      builder: (context, myCurrenciesProvider, currencyProvider, child) {
        // Show loading screen if currency provider is still loading or has no data
        if (currencyProvider.countries.isEmpty && currencyProvider.isLoading) {
          return CurrencyLoadingScreen();
        }

        // If no currency data and not loading, try to use offline data or trigger fetch
        if (currencyProvider.countries.isEmpty && !currencyProvider.isLoading) {
          // Always show a loading screen first
          bool hasOfflineData = myCurrenciesProvider.myCurrencies.isNotEmpty;

          // Schedule data processing after the loading screen appears
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;

            if (hasOfflineData) {
              // Brief intentional delay to show the loading transition before switching to offline mode
              Future.delayed(Duration(milliseconds: 800), () {
                if (!mounted) return;
                currencyProvider.createOfflineCountriesList(
                  myCurrenciesProvider.myCurrencies,
                );
              });
            } else {
              currencyProvider.fetchCountries();
            }
          });

          // Show loading screen with appropriate message while preparing
          return CurrencyLoadingScreen(
            message: hasOfflineData
                ? "Preparing Offline Mode..."
                : "Fetching Currency Data...",
            // Use shorter timeout for offline mode since we know it's going to be ready soon
            timeout: hasOfflineData
                ? Duration(seconds: 5)
                : Duration(seconds: 10),
          );
        }

        // Show error screen if there's an error and no currency data
        if (currencyProvider.error != null &&
            currencyProvider.countries.isEmpty) {
          return _buildErrorState(currencyProvider);
        }

        // Check if we have saved currencies
        if (!myCurrenciesProvider.isInitialized) {
          return _buildLoadingState();
        }

        if (myCurrenciesProvider.myCurrencies.isEmpty) {
          return _buildEmptyState();
        }

        return _buildConverterInterface(myCurrenciesProvider, currencyProvider);
      },
    );
  }

  Widget _buildLoadingState() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20.0, vertical: 50.0),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.all(Radius.circular(10.0)),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.onPrimary,
            blurRadius: 1.0,
            offset: Offset(0, 0.1),
          ),
        ],
      ),
      padding: EdgeInsets.all(40.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            color: Theme.of(context).colorScheme.primary,
          ),
          SizedBox(height: 20),
          Text(
            "Loading Your Currencies...",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: Theme.of(context).colorScheme.onPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(CurrencyProvider currencyProvider) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20.0, vertical: 50.0),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.all(Radius.circular(10.0)),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.onPrimary,
            blurRadius: 1.0,
            offset: Offset(0, 0.1),
          ),
        ],
      ),
      padding: EdgeInsets.all(40.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 60,
            color: Theme.of(context).colorScheme.error,
          ),
          SizedBox(height: 20),
          Text(
            "Failed to Load Currencies",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.onPrimary,
            ),
          ),
          SizedBox(height: 10),
          Text(
            currencyProvider.error ?? "Unknown error occurred",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Theme.of(context).colorScheme.onPrimary.withAlpha(180),
            ),
          ),
          SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () => currencyProvider.fetchCountries(),
            icon: Icon(Icons.refresh),
            label: Text("Retry"),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 15.0, vertical: 15.0),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.all(Radius.circular(10.0)),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.onPrimary,
            blurRadius: 1.0,
            offset: Offset(0, 0.1),
          ),
        ],
      ),
      padding: EdgeInsets.all(25.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.currency_exchange_outlined,
            size: 80,
            color: Theme.of(context).colorScheme.primary.withAlpha(100),
          ),
          SizedBox(height: 20),
          Text(
            "No Currencies Added",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.onPrimary,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          SizedBox(height: 12),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              "Add currencies in \" ♡ My Currencies \" to use multi-mode conversion",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Theme.of(context).colorScheme.onPrimary.withAlpha(180),
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
          SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _buildConverterInterface(
    MyCurrenciesProvider myCurrenciesProvider,
    CurrencyProvider currencyProvider,
  ) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 15.0, vertical: 15.0),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.all(Radius.circular(10.0)),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.onPrimary,
            blurRadius: 1.0,
            offset: Offset(0, 0.1),
          ),
        ],
      ),
      padding: EdgeInsets.all(20.0),
      child: Column(
        children: [
          Text(
            "Multi-Convert Currency",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w400,
              color: Theme.of(context).colorScheme.onPrimary,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          SizedBox(height: 5.0),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              "Convert to all currencies in \"My Currencies\" at once",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Theme.of(context).colorScheme.onPrimary,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
          SizedBox(height: 22.0),

          // From Currency Selection
          DropDownCurrency(
            countries: currencyProvider.getAvailableCountries(
              myCurrenciesProvider: myCurrenciesProvider,
            ),
            selectedCurrencyCode: convertFrom,
            label: "From",
            myCurrenciesProvider: myCurrenciesProvider,
            onChanged: (newValue) {
              setState(() {
                convertFrom = newValue;
                isResultAvailable = false;
                amountSymbol = currencyProvider.getCurrencySymbol(convertFrom);
              });
            },
          ),
          // Offline availability legend
          if (myCurrenciesProvider.myCurrencies.isNotEmpty)
            Padding(
              padding: EdgeInsets.only(top: 4.0),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                    ),
                  ),
                  SizedBox(width: 8),
                  Text(
                    "Available offline",
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(
                        context,
                      ).colorScheme.onPrimary.withAlpha(180),
                    ),
                  ),
                ],
              ),
            ),

          SizedBox(height: 22.0),

          // Amount Input
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Amount',
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 16,
                  color: Theme.of(context).colorScheme.onPrimary,
                ),
              ),
              SizedBox(height: 7.0),
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 15.0, vertical: 3.0),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.secondary,
                  borderRadius: BorderRadius.circular(7),
                  boxShadow: [
                    BoxShadow(
                      color: Theme.of(context).colorScheme.onPrimary,
                      blurRadius: 1.0,
                      offset: Offset(0, 0.1),
                    ),
                  ],
                ),
                child: TextField(
                  onChanged: (value) {
                    setState(() {
                      amount = double.tryParse(value) ?? 0.0;
                      isResultAvailable = false;
                    });
                  },
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    hintText: "0.00",
                    hintStyle: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w400,
                      color: Theme.of(
                        context,
                      ).colorScheme.onPrimary.withAlpha(178),
                    ),
                    filled: true,
                    isDense: true,
                    fillColor: Theme.of(context).colorScheme.secondary,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    suffixIcon: Padding(
                      padding: EdgeInsets.only(right: 12),
                      child: Text(
                        amountSymbol.isEmpty
                            ? currencyProvider.getCurrencySymbol(convertFrom)
                            : amountSymbol,
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w500,
                          color: Theme.of(context).colorScheme.onPrimary,
                        ),
                      ),
                    ),
                    suffixIconConstraints: BoxConstraints(
                      minWidth: 0,
                      minHeight: 0,
                    ),
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 20.0),

          // Convert Button
          ElevatedButton(
            onPressed: isConverting
                ? null
                : () => _performMultiConversion(myCurrenciesProvider),
            style: ElevatedButton.styleFrom(
              backgroundColor: isConverting
                  ? Theme.of(context).colorScheme.primary.withAlpha(180)
                  : Theme.of(context).colorScheme.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.0),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  isConverting
                      ? SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 1.5,
                          ),
                        )
                      : const HeroIcon(
                          HeroIcons.calculator,
                          style: HeroIconStyle.outline,
                          color: Colors.white,
                          size: 18,
                        ),
                  const SizedBox(width: 15.0),
                  Text(
                    isConverting
                        ? "Converting to ${myCurrenciesProvider.currencyCount - 1} currencies"
                        : "Convert to All Currencies",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 20.0),
                ],
              ),
            ),
          ),

          // Results Section
          if (isResultAvailable && conversionResults.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 20.0),
                Text(
                  "Conversion Results (${conversionResults.length} currencies)",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w400,
                    color: Theme.of(context).colorScheme.onPrimary,
                  ),
                ),
                ...conversionResults.map(
                  (result) => ConvertedCurrency(
                    currencyData: result.currency,
                    convertedAmount: result.convertedAmount,
                    rate: result.rate,
                    fromCurrency: convertFrom,
                    isOffline: result.isOffline,
                  ),
                ),
                Center(
                  child: Text(
                    "Last updated: Just now",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: Theme.of(
                        context,
                      ).colorScheme.onPrimary.withAlpha(180),
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Future<void> _performMultiConversion(
    MyCurrenciesProvider myCurrenciesProvider,
  ) async {
    if (convertFrom.isEmpty) {
      _showSnackBar("Please select the base currency", isError: true);
      return;
    }
    if (amount <= 0) {
      _showSnackBar("Please enter a valid amount", isError: true);
      return;
    }

    if (myCurrenciesProvider.myCurrencies.length <= 1) {
      _showSnackBar(
        "Add more currencies to use multi-mode conversion",
        isError: true,
      );
      return;
    }

    setState(() {
      isConverting = true;
      isResultAvailable = false;
      conversionResults.clear();
    });

    try {
      // Get currencies to convert to (exclude the 'from' currency)
      final targetCurrencies = myCurrenciesProvider.myCurrencies
          .where((currency) => currency.currencyCode != convertFrom)
          .toList();

      // Perform conversions
      for (final targetCurrency in targetCurrencies) {
        try {
          final result = await CurrencyConvertor.convertFromString(
            from: convertFrom,
            to: targetCurrency.currencyCode,
            amount: amount,
          );

          final conversionResult = ConversionResult(
            currency: targetCurrency,
            convertedAmount: result.convertedAmount,
            rate: result.convertedAmount / amount,
          );

          conversionResults.add(conversionResult);
        } catch (e) {
          // Try offline conversion as fallback
          final availableCurrencies = myCurrenciesProvider.myCurrencies;

          if (OfflineConversionService.canConvertOffline(
            from: convertFrom,
            to: targetCurrency.currencyCode,
            availableCurrencies: availableCurrencies,
          )) {
            final offlineResult = OfflineConversionService.convertOffline(
              from: convertFrom,
              to: targetCurrency.currencyCode,
              amount: amount,
              availableCurrencies: availableCurrencies,
            );

            if (offlineResult != null && offlineResult.error == null) {
              final conversionResult = ConversionResult(
                currency: targetCurrency,
                convertedAmount: offlineResult.convertedAmount,
                rate: offlineResult.convertedAmount / amount,
                isOffline: true,
              );
              conversionResults.add(conversionResult);
            } else {
              // Add failed conversion with error indicator
              final conversionResult = ConversionResult(
                currency: targetCurrency,
                convertedAmount: 0.0,
                rate: 0.0,
                hasError: true,
              );
              conversionResults.add(conversionResult);
            }
          } else {
            // Add failed conversion with error indicator
            final conversionResult = ConversionResult(
              currency: targetCurrency,
              convertedAmount: 0.0,
              rate: 0.0,
              hasError: true,
            );
            conversionResults.add(conversionResult);
          }
        }
      }

      setState(() {
        isConverting = false;
        isResultAvailable = true;
      });

      if (conversionResults.every((r) => r.hasError)) {
        _showSnackBar(
          "Failed to convert to any currencies. Please check your internet connection.",
          isError: true,
        );
      }
    } catch (e) {
      setState(() {
        isConverting = false;
        isResultAvailable = false;
      });
      _showSnackBar("Conversion failed: $e", isError: true);
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: isError
            ? Theme.of(context).colorScheme.error
            : Colors.green,
        duration: Duration(seconds: 2),
      ),
    );
  }
}

// Data class for conversion results
class ConversionResult {
  final CurrencyData currency;
  final double convertedAmount;
  final double rate;
  final bool hasError;
  final bool isOffline;

  ConversionResult({
    required this.currency,
    required this.convertedAmount,
    required this.rate,
    this.hasError = false,
    this.isOffline = false,
  });
}

class ConvertedCurrency extends StatelessWidget {
  const ConvertedCurrency({
    super.key,
    required this.currencyData,
    required this.convertedAmount,
    required this.rate,
    required this.fromCurrency,
    this.isOffline = false,
  });

  final CurrencyData currencyData;
  final double convertedAmount;
  final double rate;
  final String fromCurrency;
  final bool isOffline;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsetsDirectional.symmetric(vertical: 10),
      padding: EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondary,
        borderRadius: BorderRadius.circular(10.0),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.onPrimary.withAlpha(120),
            blurRadius: 1.0,
            offset: Offset(0, 0.1),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              // Currency flag or code
              SizedBox(
                width: 30,
                height: 30,
                child: currencyData.flag.isNotEmpty
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: Image.network(
                          currencyData.flag,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(
                                decoration: BoxDecoration(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.primary.withAlpha(30),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Center(
                                  child: Text(
                                    currencyData.currencyCode.substring(0, 2),
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.primary,
                                    ),
                                  ),
                                ),
                              ),
                        ),
                      )
                    : Container(
                        decoration: BoxDecoration(
                          color: Theme.of(
                            context,
                          ).colorScheme.primary.withAlpha(30),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Center(
                          child: Text(
                            currencyData.currencyCode.substring(0, 2),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ),
                      ),
              ),
              SizedBox(width: 12.0),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    currencyData.currencyName,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Theme.of(context).colorScheme.onPrimary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 2.0),
                  Text(
                    "1 $fromCurrency = ${rate.toStringAsFixed(4)} ${currencyData.currencyCode}",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: Theme.of(
                        context,
                      ).colorScheme.onPrimary.withAlpha(200),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (isOffline) ...[
                    SizedBox(height: 2.0),
                    Text(
                      "Offline mode",
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w400,
                        color: Colors.orange,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  "${currencyData.currencySymbol} ${convertedAmount.toStringAsFixed(2)}",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: convertedAmount > 0
                        ? (Theme.of(context).brightness == Brightness.dark
                              ? Color(0xFF4ADE80)
                              : Color(0xFF16A34A))
                        : Colors.red,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  currencyData.currencyCode,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: Theme.of(
                      context,
                    ).colorScheme.onPrimary.withAlpha(150),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
