import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/currency.dart';

class CurrencyService extends ChangeNotifier {
  List<Currency> _currencies = [];
  bool _loading = false;
  String? _lastUpdate;

  List<Currency> get currencies => _currencies;
  bool get loading => _loading;
  String? get lastUpdate => _lastUpdate;

  CurrencyService() {
    _currencies = Currency.populars;
    _loadCachedRates();
    _fetchRates();
  }

  double convert(double amount, Currency from, Currency to) {
    final usdAmount = amount / from.rate;
    return usdAmount * to.rate;
  }

  Currency? getByCode(String code) {
    try {
      return _currencies.firstWhere((c) => c.code == code);
    } catch (_) {
      return null;
    }
  }

  Future<void> _fetchRates() async {
    _loading = true;
    notifyListeners();
    try {
      final response = await http.get(
        Uri.parse('https://open.er-api.com/v6/latest/USD'),
      ).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final rates = data['rates'] as Map<String, dynamic>;
        for (final currency in _currencies) {
          if (rates.containsKey(currency.code)) {
            currency.rate = (rates[currency.code] as num).toDouble();
          }
        }
        _lastUpdate = DateTime.now().toString().substring(0, 19);
        _cacheRates();
      }
    } catch (_) {}
    _loading = false;
    notifyListeners();
  }

  Future<void> _loadCachedRates() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('currency_rates');
    final time = prefs.getString('currency_update');
    if (data != null) {
      final rates = jsonDecode(data) as Map<String, dynamic>;
      for (final currency in _currencies) {
        if (rates.containsKey(currency.code)) {
          currency.rate = (rates[currency.code] as num).toDouble();
        }
      }
    }
    _lastUpdate = time;
    notifyListeners();
  }

  Future<void> _cacheRates() async {
    final prefs = await SharedPreferences.getInstance();
    final rates = <String, double>{};
    for (final c in _currencies) {
      rates[c.code] = c.rate;
    }
    await prefs.setString('currency_rates', jsonEncode(rates));
    await prefs.setString('currency_update', _lastUpdate ?? '');
  }

  void refresh() => _fetchRates();
}
