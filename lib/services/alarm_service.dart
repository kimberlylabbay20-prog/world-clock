import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/alarm.dart';

class AlarmService extends ChangeNotifier {
  List<Alarm> _alarms = [];
  Timer? _timer;
  bool _isRinging = false;

  List<Alarm> get alarms => _alarms;
  bool get isRinging => _isRinging;

  AlarmService() {
    _loadAlarms();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) => _checkAlarms());
  }

  void addAlarm(Alarm alarm) {
    _alarms.add(alarm);
    notifyListeners();
    _saveAlarms();
  }

  void removeAlarm(String id) {
    _alarms.removeWhere((a) => a.id == id);
    notifyListeners();
    _saveAlarms();
  }

  void toggleAlarm(String id) {
    final idx = _alarms.indexWhere((a) => a.id == id);
    if (idx != -1) {
      _alarms[idx].enabled = !_alarms[idx].enabled;
      notifyListeners();
      _saveAlarms();
    }
  }

  void stopRinging() {
    _isRinging = false;
    notifyListeners();
  }

  void _checkAlarms() {
    final now = DateTime.now();
    for (final alarm in _alarms) {
      if (!alarm.enabled) continue;
      if (alarm.hour == now.hour && alarm.minute == now.minute) {
        if (!_isRinging) {
          _isRinging = true;
          notifyListeners();
        }
      }
    }
  }

  List<Alarm> get upcomingAlarms {
    final now = DateTime.now();
    final sorted = List<Alarm>.from(_alarms.where((a) => a.enabled));
    sorted.sort((a, b) {
      final aMin = a.hour * 60 + a.minute;
      final bMin = b.hour * 60 + b.minute;
      final nowMin = now.hour * 60 + now.minute;
      final aDiff = aMin >= nowMin ? aMin - nowMin : aMin + 1440 - nowMin;
      final bDiff = bMin >= nowMin ? bMin - nowMin : bMin + 1440 - nowMin;
      return aDiff.compareTo(bDiff);
    });
    return sorted;
  }

  Future<void> _loadAlarms() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('alarms');
    if (data != null) {
      final list = jsonDecode(data) as List;
      _alarms = list.map((e) => Alarm.fromJson(e as Map<String, dynamic>)).toList();
    }
    notifyListeners();
  }

  Future<void> _saveAlarms() async {
    final prefs = await SharedPreferences.getInstance();
    final data = jsonEncode(_alarms.map((a) => a.toJson()).toList());
    await prefs.setString('alarms', data);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
