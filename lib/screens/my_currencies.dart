import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:currency_converter_v2/provider/my_currencies_provider.dart';
import 'package:currency_converter_v2/provider/currency_provider.dart';
import 'package:currency_converter_v2/provider/user_choice_provider.dart';
import 'package:currency_converter_v2/widgets/currency_drop_down.dart';
import 'package:currency_converter_v2/hive/currency_data.dart';

class MyCurrenciesScreen extends StatefulWidget {
  const MyCurrenciesScreen({super.key});

  @override
  State<MyCurrenciesScreen> createState() => _MyCurrenciesScreenState();
}

class _MyCurrenciesScreenState extends State<MyCurrenciesScreen> {
  bool isPopupOpen = false;
  String selectedCurrencyCode = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<MyCurrenciesProvider>(
        builder: (context, myCurrenciesProvider, child) {
          return Stack(
            children: [
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        'Add currency for offline and multi currency conversion',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                          color: Theme.of(context).colorScheme.onPrimary,
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              '${myCurrenciesProvider.currencyCount} selected currencies ● Rates vs USD',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                                color: Theme.of(
                                  context,
                                ).colorScheme.onPrimary.withAlpha(180),
                                overflow: TextOverflow.fade,
                              ),
                            ),
                          ),
                          if (myCurrenciesProvider.currencyCount > 0)
                            TextButton.icon(
                              onPressed: myCurrenciesProvider.isLoading
                                  ? null
                                  : () => myCurrenciesProvider.updateAllRates(),
                              icon: myCurrenciesProvider.isLoading
                                  ? SizedBox(
                                      width: 1,
                                      height: 14,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.primary,
                                      ),
                                    )
                                  : Icon(
                                      Icons.refresh,
                                      size: 18,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.primary,
                                    ),
                              label: Text(
                                'Update',
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                        ],
                      ),

                      // Show error if any
                      if (myCurrenciesProvider.error != null)
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(12),
                          margin: EdgeInsets.only(bottom: 10),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.errorContainer,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.error_outline,
                                color: Theme.of(context).colorScheme.error,
                                size: 16,
                              ),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  myCurrenciesProvider.error!,
                                  style: TextStyle(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onErrorContainer,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: () =>
                                    myCurrenciesProvider.clearError(),
                                child: Text('Dismiss'),
                              ),
                            ],
                          ),
                        ),

                      // List of added currencies
                      ...myCurrenciesProvider.myCurrencies.map(
                        (currency) => Consumer<UserChoiceProvider>(
                          builder: (context, userChoiceProvider, child) {
                            return AddedCurrency(
                              currencyData: currency,
                              onRemove: () =>
                                  _removeCurrency(currency.currencyCode),
                              isPrimary:
                                  currency.currencyCode ==
                                  userChoiceProvider.primaryCurrency,
                            );
                          },
                        ),
                      ),

                      SizedBox(height: 20.0),
                    ],
                  ),
                ),
              ),

              // Add currency popup
              if (isPopupOpen) _buildAddCurrencyPopup(),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        foregroundColor: Colors.white,
        backgroundColor: Theme.of(context).colorScheme.primary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(50.0),
        ),
        elevation: 4.0,
        onPressed: () {
          setState(() {
            isPopupOpen = true;
            selectedCurrencyCode = '';
          });
        },
        child: Icon(Icons.add),
      ),
    );
  }

  Widget _buildAddCurrencyPopup() {
    return Container(
      color: Theme.of(context).colorScheme.surface.withAlpha(240),
      child: Container(
        width: double.infinity,
        height: MediaQuery.of(context).size.height * 0.70,
        margin: EdgeInsets.symmetric(horizontal: 18, vertical: 50),
        padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.secondaryContainer,
          borderRadius: BorderRadius.circular(12.0),
          boxShadow: [
            BoxShadow(
              color: Theme.of(context).colorScheme.onPrimary.withAlpha(200),
              blurRadius: 3.0,
              offset: Offset(0, 0.2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(width: 40),
                Flexible(
                  child: Text(
                    'Add Currency',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w500,
                      color: Theme.of(context).colorScheme.onPrimary,
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.close, color: Colors.red, size: 21),
                  onPressed: () {
                    setState(() {
                      isPopupOpen = false;
                      selectedCurrencyCode = '';
                    });
                  },
                ),
              ],
            ),
            SizedBox(height: 20.0),

            // Currency Dropdown
            Consumer2<CurrencyProvider, MyCurrenciesProvider>(
              builder:
                  (context, currencyProvider, myCurrenciesProvider, child) {
                    if (currencyProvider.countries.isEmpty) {
                      return SizedBox(
                        height: 60,
                        child: Center(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                              SizedBox(width: 12),
                              Text('Loading currencies...'),
                            ],
                          ),
                        ),
                      );
                    }

                    // Filter out already added currencies
                    final availableCurrencies = currencyProvider.countries
                        .where(
                          (country) => !myCurrenciesProvider.isCurrencyAdded(
                            country.currencyCode,
                          ),
                        )
                        .toList();

                    if (availableCurrencies.isEmpty) {
                      return SizedBox(
                        height: 60,
                        child: Center(
                          child: Text(
                            'All available currencies have been added!',
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.onPrimary,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      );
                    }

                    return DropDownCurrency(
                      countries: availableCurrencies,
                      selectedCurrencyCode: selectedCurrencyCode.isEmpty
                          ? availableCurrencies.first.currencyCode
                          : selectedCurrencyCode,
                      label: "Select Currency to Add",
                      onChanged: (currencyCode) {
                        setState(() {
                          selectedCurrencyCode = currencyCode;
                        });
                      },
                    );
                  },
            ),

            SizedBox(height: 30.0),

            // Add button
            Consumer2<CurrencyProvider, MyCurrenciesProvider>(
              builder:
                  (context, currencyProvider, myCurrenciesProvider, child) {
                    final isAddingCurrency = myCurrenciesProvider.isLoading;
                    final canAdd =
                        selectedCurrencyCode.isNotEmpty &&
                        currencyProvider.countries.isNotEmpty &&
                        !isAddingCurrency;

                    return SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: canAdd ? () => _addCurrency() : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(
                            context,
                          ).colorScheme.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10.0),
                          ),
                        ),
                        child: isAddingCurrency
                            ? Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  ),
                                  SizedBox(width: 12),
                                  Text(
                                    'Adding Currency...',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              )
                            : Text(
                                'Add Currency',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    );
                  },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addCurrency() async {
    if (selectedCurrencyCode.isEmpty) return;

    final currencyProvider = Provider.of<CurrencyProvider>(
      context,
      listen: false,
    );
    final myCurrenciesProvider = Provider.of<MyCurrenciesProvider>(
      context,
      listen: false,
    );

    // Find the selected country
    final selectedCountry = currencyProvider.countries.firstWhere(
      (country) => country.currencyCode == selectedCurrencyCode,
    );

    // Add the currency
    final success = await myCurrenciesProvider.addCurrencyFromCountry(
      selectedCountry,
    );

    if (success && mounted) {
      // Close popup and show success message
      setState(() {
        isPopupOpen = false;
        selectedCurrencyCode = '';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${selectedCountry.currencyName} added successfully!',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
          ),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _removeCurrency(String currencyCode) async {
    // Show confirmation dialog
    final shouldRemove = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Remove Currency'),
        content: Text(
          'Are you sure you want to remove this currency from your collection?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text('Remove'),
          ),
        ],
      ),
    );

    if (shouldRemove == true) {
      if (!mounted) return; // Check if widget is still mounted

      final myCurrenciesProvider = Provider.of<MyCurrenciesProvider>(
        context,
        listen: false,
      );
      final userChoiceProvider = Provider.of<UserChoiceProvider>(
        context,
        listen: false,
      );
      final success = await myCurrenciesProvider.removeCurrency(
        currencyCode,
        primaryCurrencyCode: userChoiceProvider.primaryCurrency,
      );

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Currency removed successfully.',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            backgroundColor: Colors.orange,
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }
}

class AddedCurrency extends StatelessWidget {
  const AddedCurrency({
    super.key,
    required this.currencyData,
    required this.onRemove,
    this.isPrimary = false,
  });

  final CurrencyData currencyData;
  final VoidCallback onRemove;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 75,
      margin: EdgeInsetsDirectional.symmetric(vertical: 7),
      padding: EdgeInsets.all(15.0),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(12.0),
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
              // Country flag or code
              SizedBox(
                width: 25,
                height: 25,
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
                                      fontSize: 12,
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
                              fontSize: 12,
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
                  SizedBox(
                    width: 0.40 * MediaQuery.of(context).size.width,
                    child: Text(
                      currencyData.currencyName,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Theme.of(context).colorScheme.onPrimary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    '${currencyData.currencyCode} ● ${currencyData.currencySymbol}',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: Theme.of(
                        context,
                      ).colorScheme.onPrimary.withAlpha(200),
                    ),
                  ),
                ],
              ),
            ],
          ),
          Container(
            constraints: BoxConstraints(maxWidth: 120),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  currencyData.currentRate?.toStringAsFixed(2) ?? 'N/A',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: _getRateColor(context, currencyData.currentRate),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(width: 3),
                IconButton(
                  onPressed: isPrimary ? null : onRemove,
                  icon: Icon(
                    isPrimary ? Icons.star : Icons.delete_outline,
                    color: isPrimary
                        ? Theme.of(context).colorScheme.primary
                        : Colors.red,
                    size: 18,
                  ),
                  constraints: BoxConstraints(minWidth: 30, minHeight: 30),
                  padding: EdgeInsets.zero,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getRateColor(BuildContext context, double? rate) {
    if (rate == null) return Theme.of(context).colorScheme.onPrimary;

    if (rate == 1.0) {
      return Theme.of(context).colorScheme.primary;
    } else if (rate > 1.0) {
      return Theme.of(context).brightness == Brightness.dark
          ? Color(0xFF4ADE80)
          : Color(0xFF16A34A);
    } else {
      return Color(0xFFEF4444);
    }
  }
}
