import 'package:currency_converter_v2/provider/currency_provider.dart';
import 'package:currency_converter_v2/provider/user_choice_provider.dart';
import 'package:currency_converter_v2/provider/my_currencies_provider.dart';
import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';
import 'package:provider/provider.dart';
import 'package:currency_converter_v2/widgets/currency_drop_down.dart';
import 'package:currency_converter_v2/widgets/currency_loading_screen.dart';

class SingleModeConverter extends StatefulWidget {
  const SingleModeConverter({super.key});

  @override
  State<SingleModeConverter> createState() => _SingleModeConverterState();
}

class _SingleModeConverterState extends State<SingleModeConverter> {
  late String convertFrom = '';
  late String convertTo = '';
  late bool isConverting = false;
  late bool isResultAvailable = false;
  late double amount = 0.0;
  late String amountSymbol = '';

  @override
  void initState() {
    super.initState();
    // waits for build and then put country data on it
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<CurrencyProvider>(context, listen: false);

      // If data is already initialized, just set defaults
      if (provider.isInitialized && provider.countries.isNotEmpty) {
        _setDefaultCurrencies(provider);
      } else {
        // Force fetch if no data available
        provider.fetchCountries().then((_) {
          if (mounted && provider.countries.isNotEmpty) {
            _setDefaultCurrencies(provider);
          }
        });
      }
    });
  }

  void _setDefaultCurrencies(CurrencyProvider provider) {
    final userChoiceProvider = Provider.of<UserChoiceProvider>(
      context,
      listen: false,
    );
    final primaryCurrencyCode = userChoiceProvider.primaryCurrency;

    setState(() {
      // Try to use the primary currency as the "From" currency
      if (provider.countries.any(
        (c) => c.currencyCode == primaryCurrencyCode,
      )) {
        convertFrom = primaryCurrencyCode;
      } else {
        // Fallback to first available currency
        convertFrom = provider.countries.isNotEmpty
            ? provider.countries.first.currencyCode
            : '';
      }

      // Set "To" currency to something different from "From"
      convertTo = provider.countries.length > 1
          ? provider.countries
                .firstWhere(
                  (c) => c.currencyCode != convertFrom,
                  orElse: () => provider.countries.length > 1
                      ? provider.countries[1]
                      : provider.countries.first,
                )
                .currencyCode
          : (provider.countries.isNotEmpty
                ? provider.countries.first.currencyCode
                : '');

      amountSymbol = provider.getCurrencySymbol(convertFrom);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CurrencyProvider>(
      builder: (context, provider, child) {
        // Show loading screen if no currencies are available yet or still loading
        if (provider.countries.isEmpty && provider.isLoading) {
          return CurrencyLoadingScreen();
        }

        // If no data and not loading, try to use offline data first before fetching
        if (provider.countries.isEmpty && !provider.isLoading) {
          // Check if we have stored currencies for offline mode
          final myCurrenciesProvider = Provider.of<MyCurrenciesProvider>(
            context,
            listen: false,
          );

          // Always show a loading screen first
          bool hasOfflineData = myCurrenciesProvider.myCurrencies.isNotEmpty;

          // Schedule data processing after the loading screen appears
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;

            if (hasOfflineData) {
              // Brief intentional delay to show the loading transition before switching to offline mode
              Future.delayed(Duration(milliseconds: 800), () {
                if (!mounted) return;
                // Use a safer approach - don't modify state during build
                provider.createOfflineCountriesList(
                  myCurrenciesProvider.myCurrencies,
                );
              });
            } else {
              provider.fetchCountries();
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

        // Show error screen if there's an error and no data
        if (provider.error != null && provider.countries.isEmpty) {
          final myCurrenciesProvider = Provider.of<MyCurrenciesProvider>(
            context,
            listen: false,
          );

          final bool isOfflineError =
              provider.error != null &&
              (provider.error!.contains(
                    "No currencies with valid exchange rates",
                  ) ||
                  provider.error!.contains("Using offline data"));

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
                  isOfflineError ? Icons.wifi_off : Icons.error_outline,
                  size: 60,
                  color: Theme.of(context).colorScheme.error,
                ),
                const SizedBox(height: 20),
                Text(
                  isOfflineError
                      ? "Offline Mode Issue"
                      : "Failed to Load Currencies",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.onPrimary,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  isOfflineError
                      ? "You appear to be offline and no currencies with valid exchange rates were found. Please add currencies in 'My Currencies' when online."
                      : (provider.error ?? "Unknown error occurred"),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Theme.of(
                      context,
                    ).colorScheme.onPrimary.withAlpha(180),
                  ),
                ),
                const SizedBox(height: 20),
                if (isOfflineError && myCurrenciesProvider.myCurrencies.isEmpty)
                  Text(
                    "Navigate to 'My Currencies' tab to add currencies when you're online.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      fontStyle: FontStyle.italic,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: () => provider.fetchCountries(),
                  icon: Icon(Icons.refresh),
                  label: Text("Try Again"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          );
        }

        // Show the main converter interface
        return _buildConverterInterface(context);
      },
    );
  }

  Widget _buildConverterInterface(BuildContext context) {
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
      padding: EdgeInsets.all(20.0),
      child: Column(
        children: [
          Text(
            "Convert Currency",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w400,
              color: Theme.of(context).colorScheme.onPrimary,
            ),
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 5.0),
          Text(
            "Get real-time exchange rates",
            style: TextStyle(
              fontSize: 15,
              color: Theme.of(context).colorScheme.onPrimary,
              fontWeight: FontWeight.w400,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 22.0),

          // "From" Currency Dropdown
          Consumer<CurrencyProvider>(
            builder: (context, provider, child) {
              // Only auto-set if we don't have a value and countries are available
              if (convertFrom.isEmpty && provider.countries.isNotEmpty) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) {
                    _setDefaultCurrencies(provider);
                  }
                });
              }

              // Update amount symbol when currency changes
              if (convertFrom.isNotEmpty) {
                amountSymbol = provider.getCurrencySymbol(convertFrom);
              }

              return DropDownCurrency(
                countries: provider.getAvailableCountries(
                  myCurrenciesProvider: Provider.of<MyCurrenciesProvider>(
                    context,
                    listen: false,
                  ),
                ),
                selectedCurrencyCode: convertFrom,
                label: "From",
                myCurrenciesProvider: Provider.of<MyCurrenciesProvider>(
                  context,
                  listen: false,
                ),
                onChanged: (value) {
                  setState(() {
                    convertFrom = value;
                    isResultAvailable = false;
                    amountSymbol = provider.getCurrencySymbol(convertFrom);
                  });
                },
              );
            },
          ),
          // Offline availability legend
          Consumer<MyCurrenciesProvider>(
            builder: (context, myCurrenciesProvider, child) {
              if (myCurrenciesProvider.myCurrencies.isNotEmpty) {
                return Padding(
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
                      const SizedBox(width: 8),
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
                );
              }
              return const SizedBox.shrink();
            },
          ),
          const SizedBox(height: 22.0),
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
              const SizedBox(height: 7.0),
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 15.0, vertical: 3.0),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.secondaryContainer,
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
                  // controller: TextEditingController(text: "0.00"),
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
                    fillColor: Theme.of(context).colorScheme.secondaryContainer,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    suffixIcon: Padding(
                      padding: EdgeInsets.only(right: 12),
                      child: Text(
                        amountSymbol,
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
              const SizedBox(height: 12.0),
            ],
          ),
          //swap icon here
          IconButton(
            icon: Container(
              padding: EdgeInsets.all(7.0),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Theme.of(context).colorScheme.primary,
                  width: 1.0,
                ),
              ),
              child: Icon(Icons.swap_vert, color: Colors.white, size: 25.0),
            ),
            onPressed: () {
              if (convertFrom.isNotEmpty && convertTo.isNotEmpty) {
                setState(() {
                  String temp = convertFrom;
                  convertFrom = convertTo;
                  convertTo = temp;
                  isResultAvailable = false;
                  // Update the amount symbol for the new "from" currency
                  final provider = Provider.of<CurrencyProvider>(
                    context,
                    listen: false,
                  );
                  amountSymbol = provider.getCurrencySymbol(convertFrom);
                });
              }
            },
          ),
          const SizedBox(height: 12.0),
          // "To" Currency Dropdown
          Consumer<CurrencyProvider>(
            builder: (context, provider, child) {
              // Only auto-set if we don't have a value and countries are available
              if (convertTo.isEmpty && provider.countries.isNotEmpty) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) {
                    _setDefaultCurrencies(provider);
                  }
                });
              }

              return DropDownCurrency(
                countries: provider.getAvailableCountries(
                  myCurrenciesProvider: Provider.of<MyCurrenciesProvider>(
                    context,
                    listen: false,
                  ),
                ),
                selectedCurrencyCode: convertTo,
                label: "To",
                myCurrenciesProvider: Provider.of<MyCurrenciesProvider>(
                  context,
                  listen: false,
                ),
                onChanged: (value) {
                  setState(() {
                    convertTo = value;
                    isResultAvailable = false;
                  });
                },
              );
            },
          ),
          const SizedBox(height: 20.0),
          ElevatedButton(
            onPressed: () async {
              final provider = Provider.of<CurrencyProvider>(
                context,
                listen: false,
              );

              if (convertFrom.isEmpty || convertTo.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      "Please select both currencies",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    backgroundColor: Theme.of(context).colorScheme.error,
                    duration: Duration(seconds: 1),
                  ),
                );
                return;
              }
              if (convertFrom == convertTo) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      "Conversion currencies cannot be the same",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    backgroundColor: Theme.of(context).colorScheme.error,
                    duration: Duration(seconds: 1),
                  ),
                );
                return;
              }
              if (amount <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      "Please enter a valid amount",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    backgroundColor: Theme.of(context).colorScheme.error,
                    duration: Duration(seconds: 1),
                  ),
                );
                return;
              }

              setState(() {
                isConverting = true;
                isResultAvailable = false;
              });

              // Call the conversion method from provider
              final myCurrenciesProvider = Provider.of<MyCurrenciesProvider>(
                context,
                listen: false,
              );
              await provider.convert(
                convertFrom,
                convertTo,
                amount,
                myCurrenciesProvider: myCurrenciesProvider,
              );

              setState(() {
                isConverting = false;
                isResultAvailable = true;
              });
            },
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
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 1.5,
                          ),
                        )
                      : const HeroIcon(
                          HeroIcons.calculator,
                          style: HeroIconStyle
                              .outline, // Outlined icons are used by default.
                          color: Colors.white,
                          size: 18,
                        ),
                  const SizedBox(width: 12.0),
                  Flexible(
                    child: isConverting
                        ? const Text(
                            "Converting...",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                            overflow: TextOverflow.ellipsis,
                          )
                        : const Text(
                            "Convert ",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 5.0),
          // Results Section
          Consumer<CurrencyProvider>(
            builder: (context, provider, child) {
              if (isResultAvailable && provider.convertedAmount != null) {
                return Container(
                  width: double.infinity,
                  margin: EdgeInsetsDirectional.symmetric(vertical: 15),
                  padding: EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(10.0),
                    boxShadow: [
                      BoxShadow(
                        color: Theme.of(
                          context,
                        ).colorScheme.onPrimary.withAlpha(120),
                        blurRadius: 1.0,
                        offset: Offset(0, 0.1),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        "Converted Amount",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w400,
                          color: Theme.of(context).colorScheme.onPrimary,
                        ),
                      ),
                      const SizedBox(height: 5.0),
                      Text(
                        "${provider.getCurrencySymbol(convertTo)} ${provider.convertedAmount!.toStringAsFixed(2)}",
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Color(0xFF4ADE80)
                              : Color(0xFF16A34A),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 12.0),
                      Text(
                        "1 $convertFrom = ${(provider.convertedAmount! / amount).toStringAsFixed(4)} $convertTo",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: Theme.of(context).colorScheme.onPrimary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 3.0),
                      Text(
                        provider.error != null &&
                                provider.error!.contains("Offline conversion")
                            ? "Offline mode (using saved rates)"
                            : "Last updated: Just now",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color:
                              provider.error != null &&
                                  provider.error!.contains("Offline conversion")
                              ? Colors.orange
                              : Theme.of(
                                  context,
                                ).colorScheme.onPrimary.withAlpha(180),
                        ),
                      ),
                    ],
                  ),
                );
              } else if (isResultAvailable && provider.error != null) {
                return Container(
                  width: double.infinity,
                  margin: EdgeInsetsDirectional.symmetric(vertical: 15),
                  padding: EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(10.0),
                    boxShadow: [
                      BoxShadow(
                        color: Theme.of(context).colorScheme.onPrimary,
                        blurRadius: 1.0,
                        offset: Offset(0, 0.1),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(
                        provider.error!,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                          color: Theme.of(context).colorScheme.onError,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: () async {
                          setState(() {
                            isConverting = true;
                            isResultAvailable = false;
                          });
                          final myCurrenciesProvider =
                              Provider.of<MyCurrenciesProvider>(
                                context,
                                listen: false,
                              );
                          await provider.convert(
                            convertFrom,
                            convertTo,
                            amount,
                            myCurrenciesProvider: myCurrenciesProvider,
                          );
                          setState(() {
                            isConverting = false;
                            isResultAvailable = true;
                          });
                        },
                        child: Text("Retry"),
                      ),
                    ],
                  ),
                );
              } else {
                return const SizedBox.shrink();
              }
            },
          ),
        ],
      ),
    );
  }
}
