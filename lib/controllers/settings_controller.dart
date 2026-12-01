import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_colors.dart';

/// CONTROLLER: app preferences (saved on this device).
class SettingsController extends ChangeNotifier {
  SettingsController._();
  static final SettingsController instance = SettingsController._();

  static const _kTask = 'set_taskReminders';
  static const _kEvent = 'set_eventAlerts';
  static const _kLead = 'set_remindBefore';
  static const _kDarkMode = 'set_darkMode';

  /// minutes -> label
  static const leadOptions = {
    15: '15 minutes',
    30: '30 minutes',
    60: '1 hour',
    1440: '1 day',
  };

  late SharedPreferences _prefs;
  bool taskReminders = true;
  bool eventAlerts = true;
  bool darkMode = false;
  int remindBeforeMinutes = 30;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    taskReminders = _prefs.getBool(_kTask) ?? true;
    eventAlerts = _prefs.getBool(_kEvent) ?? true;
    darkMode = _prefs.getBool(_kDarkMode) ?? false;
    AppColors.useDarkMode(darkMode);
    remindBeforeMinutes = _prefs.getInt(_kLead) ?? 30;
  }

  String get leadLabel =>
      leadOptions[remindBeforeMinutes] ?? '$remindBeforeMinutes minutes';

  Future<void> setTaskReminders(bool v) async {
    taskReminders = v;
    await _prefs.setBool(_kTask, v);
    notifyListeners();
  }

  Future<void> setEventAlerts(bool v) async {
    eventAlerts = v;
    await _prefs.setBool(_kEvent, v);
    notifyListeners();
  }

  Future<void> setDarkMode(bool v) async {
    if (v == darkMode) return;
    final previous = darkMode;
    darkMode = v;
    AppColors.useDarkMode(v);
    notifyListeners();
    try {
      final saved = await _prefs.setBool(_kDarkMode, v);
      if (!saved) throw StateError('Could not save the appearance setting');
    } catch (_) {
      darkMode = previous;
      AppColors.useDarkMode(previous);
      notifyListeners();
      rethrow;
    }
  }

  Future<void> setRemindBefore(int minutes) async {
    remindBeforeMinutes = minutes;
    await _prefs.setInt(_kLead, minutes);
    notifyListeners();
  }
}
