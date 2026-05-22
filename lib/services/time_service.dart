import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../models/city_clock.dart';

class TimeService extends ChangeNotifier {
  List<CityClock> _cities = [];
  Timer? _timer;
  DateTime _now = DateTime.now();

  List<CityClock> get cities => _cities;
  DateTime get now => _now;

  TimeService() {
    _loadCities();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      _now = DateTime.now();
      notifyListeners();
    });
  }

  DateTime? getTimeForCity(CityClock city) {
    try {
      final utc = DateTime.now().toUtc();
      return utc.add(Duration(hours: city.utcOffset.toInt(), minutes: ((city.utcOffset - city.utcOffset.toInt()) * 60).toInt()));
    } catch (_) {
      return null;
    }
  }

  String formatTime(DateTime? dt, {bool showSeconds = true}) {
    if (dt == null) return '--:--';
    if (showSeconds) {
      return DateFormat('HH:mm:ss').format(dt);
    }
    return DateFormat('HH:mm').format(dt);
  }

  String formatDate(DateTime? dt) {
    if (dt == null) return '';
    return DateFormat('EEEE, MMMM d, yyyy').format(dt);
  }

  String formatDay(DateTime? dt) {
    if (dt == null) return '';
    return DateFormat('EEE, MMM d').format(dt);
  }

  void addCity(CityClock city) {
    _cities.add(city);
    notifyListeners();
    _saveCities();
  }

  void removeCity(String id) {
    _cities.removeWhere((c) => c.id == id);
    notifyListeners();
    _saveCities();
  }

  void reorderCities(int oldIndex, int newIndex) {
    if (newIndex > oldIndex) newIndex--;
    final city = _cities.removeAt(oldIndex);
    _cities.insert(newIndex, city);
    notifyListeners();
    _saveCities();
  }

  bool hasCity(String id) => _cities.any((c) => c.id == id);

  void loadDefaults() {
    if (_cities.isEmpty) {
      _cities = CityClock.defaults;
      notifyListeners();
      _saveCities();
    }
  }

  Future<void> _loadCities() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('cities');
    if (data != null) {
      final list = jsonDecode(data) as List;
      _cities = list.map((e) => CityClock.fromJson(e as Map<String, dynamic>)).toList();
    }
    if (_cities.isEmpty) {
      _cities = CityClock.defaults;
    }
    notifyListeners();
  }

  Future<void> _saveCities() async {
    final prefs = await SharedPreferences.getInstance();
    final data = jsonEncode(_cities.map((c) => c.toJson()).toList());
    await prefs.setString('cities', data);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
