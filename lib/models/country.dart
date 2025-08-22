class Country {
  final String code; // country shorthand eg: NP for Nepal
  final String name; // country name eg: Nepal
  final String flag; // png
  final String currencyCode; // currency code eg: NPR
  final String currencyName; // currency name eg: Nepalese Rupee
  final String currencySymbol; // currency symbol eg: रू

  Country({
    required this.code,
    required this.name,
    required this.flag,
    required this.currencyCode,
    required this.currencyName,
    required this.currencySymbol,
  });

  factory Country.fromMap(Map<String, dynamic> map) {
    final currencies = map['currencies'] as Map<String, dynamic>?;
    String currencyKey = '';
    String currencyName = '';
    String currencySymbol = '';

    if (currencies != null && currencies.isNotEmpty) {
      currencyKey = currencies.keys.first;
      final currencyData = currencies[currencyKey] as Map<String, dynamic>?;
      currencyName = currencyData?['name'] ?? '';
      currencySymbol = currencyData?['symbol'] ?? '';
    }
    return Country(
      code: map['cca2'] ?? '',
      name: map['name']['common'] ?? '',
      flag: map['flags']['png'] ?? '',
      currencyCode: currencyKey,
      currencyName: currencyName,
      currencySymbol: currencySymbol,
    );
  }
}
