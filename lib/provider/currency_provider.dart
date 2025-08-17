import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:currency_converter_v2/hive/currency_data.dart';

class CurrencyDataProvider extends ChangeNotifier {
  late Box<CurrencyData> _currencyBox;

  CurrencyDataProvider() {
    _loadFromHive();
  }

  Future<void> _loadFromHive() async {
    _currencyBox = await Hive.openBox<CurrencyData>('currencyData');
    notifyListeners();
  }

  CurrencyData? getCurrencyData(String currencyCode) {
    return _currencyBox.get(currencyCode);
  }

  Future<void> saveCurrencyData(CurrencyData currencyData) async {
    await _currencyBox.put(currencyData.currencyCode, currencyData);
    notifyListeners();
  }
}
