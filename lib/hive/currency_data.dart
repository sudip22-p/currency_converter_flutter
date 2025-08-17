import 'package:hive/hive.dart';

part 'currency_data.g.dart';

@HiveType(typeId: 0)
class CurrencyData extends HiveObject {
  @HiveField(0)
  final String countryName;

  @HiveField(1)
  final String currencyCode;

  @HiveField(2)
  final String currencyName;

  @HiveField(3)
  final String currencySymbol;

  @HiveField(4)
  final String flag;

  @HiveField(5)
  final double? currentRate; // Current exchange rate relative to base currency

  CurrencyData({
    required this.countryName,
    required this.currencyCode,
    required this.currencyName,
    required this.currencySymbol,
    required this.flag,
    this.currentRate,
  });
}
