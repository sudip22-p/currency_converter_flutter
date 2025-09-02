import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';
import 'package:currency_converter_v2/models/country.dart';
import 'package:currency_converter_v2/provider/my_currencies_provider.dart';
import 'package:currency_converter_v2/services/offline_conversion_service.dart';
import 'package:dropdown_search/dropdown_search.dart';

class DropDownCurrency extends StatelessWidget {
  const DropDownCurrency({
    super.key,
    required this.countries,
    required this.selectedCurrencyCode,
    required this.label,
    required this.onChanged,
    this.myCurrenciesProvider,
  });
  final List<Country> countries;
  final String selectedCurrencyCode;
  final String label;
  final ValueChanged<String> onChanged;
  final MyCurrenciesProvider? myCurrenciesProvider;

  // Helper method to check if a currency is available offline
  bool _isCurrencyAvailableOffline(String currencyCode) {
    if (myCurrenciesProvider == null) return false;

    final availableCurrencies =
        OfflineConversionService.getOfflineCapableCurrencies(
          myCurrenciesProvider!.myCurrencies,
        );

    return availableCurrencies.any((c) => c.currencyCode == currencyCode);
  }

  @override
  Widget build(BuildContext context) {
    // Filter to get unique currencies only (remove duplicates)
    final uniqueCountries = <String, Country>{};
    for (final country in countries) {
      if (country.currencyCode.isNotEmpty &&
          !uniqueCountries.containsKey(country.currencyCode)) {
        uniqueCountries[country.currencyCode] = country;
      }
    }
    final uniqueCurrencyList = uniqueCountries.values.toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 16,
            color: Theme.of(context).colorScheme.onPrimary,
          ),
        ),
        SizedBox(height: 8.0),
        Container(
          width: double.infinity,
          height: 40.0,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.secondary,
            borderRadius: BorderRadius.circular(7),
            boxShadow: [
              BoxShadow(
                color: Theme.of(context).colorScheme.onPrimary,
                blurRadius: 1.0,
                offset: const Offset(0, 0.1),
              ),
            ],
          ),
          child: DropdownSearch<Country>(
            items: (filter, infiniteScrollProps) => uniqueCurrencyList,
            decoratorProps: DropDownDecoratorProps(
              baseStyle: TextStyle(
                color: Theme.of(context).colorScheme.onPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w400,
                letterSpacing: 0.5,
                overflow: TextOverflow.ellipsis,
              ),
              decoration: InputDecoration(
                hintText: "Select Currency",
                hintStyle: TextStyle(
                  color: Theme.of(context).colorScheme.onPrimary.withAlpha(178),
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  fontStyle: FontStyle.italic,
                ),
                filled: true,
                fillColor: Theme.of(context).colorScheme.secondary,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(7),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(7),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(7),
                  borderSide: BorderSide.none,
                ),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 15.0,
                  vertical: 4.0,
                ),
                isDense: true,
                suffixIcon: HeroIcon(
                  HeroIcons.chevronDown,
                  style: HeroIconStyle.outline,
                  color: Theme.of(context).colorScheme.onPrimary,
                  size: 16,
                ),
              ),
            ),
            selectedItem: uniqueCurrencyList.firstWhere(
              (c) => c.currencyCode == selectedCurrencyCode,
              orElse: () => uniqueCurrencyList.isNotEmpty
                  ? uniqueCurrencyList.first
                  : Country(
                      code: '',
                      name: '',
                      currencyCode: '',
                      currencyName: '',
                      currencySymbol: '',
                      flag: '',
                    ),
            ),
            itemAsString: (Country country) =>
                "${country.currencyName} (${country.currencyCode})",
            compareFn: (Country item1, Country item2) =>
                item1.currencyCode == item2.currencyCode,
            popupProps: PopupProps.menu(
              showSearchBox: true,
              searchFieldProps: TextFieldProps(
                decoration: InputDecoration(
                  hintText: "Search currency...",
                  hintStyle: TextStyle(
                    color: Theme.of(
                      context,
                    ).colorScheme.onPrimary.withAlpha(150),
                    fontSize: 16,
                    fontStyle: FontStyle.italic,
                  ),
                  prefixIcon: HeroIcon(
                    HeroIcons.magnifyingGlass,
                    style: HeroIconStyle.outline,
                    color: Theme.of(
                      context,
                    ).colorScheme.onPrimary.withAlpha(178),
                    size: 16,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(4),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(4),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(4),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 8.0,
                    vertical: 4.0, // Very small vertical padding
                  ),
                  isDense: true,
                ),
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                ),
              ),
              itemBuilder: (context, country, isSelected, isHighlighted) {
                return Container(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  color: isHighlighted
                      ? Theme.of(context).colorScheme.primary.withAlpha(30)
                      : null,
                  child: Row(
                    children: [
                      SizedBox(
                        width: 25,
                        height: 25,
                        child: Stack(
                          children: [
                            // Flag icon shows immediately
                            Icon(
                              Icons.flag_outlined,
                              size: 20,
                              color: Theme.of(
                                context,
                              ).colorScheme.onPrimary.withAlpha(178),
                            ),
                            // Network image loads on top
                            Image.network(
                              country.flag,
                              width: 25,
                              height: 25,
                              fit: BoxFit.cover,
                              loadingBuilder: (context, child, loadingProgress) {
                                if (loadingProgress == null) return child;
                                // Return transparent while loading to show icon behind
                                return SizedBox.shrink();
                              },
                              errorBuilder: (context, error, stackTrace) {
                                // Return transparent on error to show icon behind
                                return SizedBox.shrink();
                              },
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          "${country.currencyName} (${country.currencyCode})",
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w500, // Made bold
                            letterSpacing: 0.3, // Added letter spacing
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      // Offline availability indicator
                      if (_isCurrencyAvailableOffline(country.currencyCode))
                        Container(
                          margin: EdgeInsets.only(left: 8),
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: Colors.green,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
            onChanged: (Country? country) {
              if (country != null) {
                onChanged(country.currencyCode);
              }
            },
          ),
        ),
        SizedBox(height: 15.0),
      ],
    );
  }
}
