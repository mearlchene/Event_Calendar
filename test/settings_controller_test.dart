import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:event_calendar/controllers/settings_controller.dart';
import 'package:event_calendar/core/app_colors.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('loads and persists the dark mode preference', () async {
    SharedPreferences.setMockInitialValues({'set_darkMode': true});
    final settings = SettingsController.instance;

    await settings.init();
    expect(settings.darkMode, isTrue);
    expect(AppColors.green800, const Color(0xFFD1E6D7));

    var notifications = 0;
    void listener() => notifications++;
    settings.addListener(listener);
    final save = settings.setDarkMode(false);
    expect(settings.darkMode, isFalse);
    expect(AppColors.green800, const Color(0xFF124B26));
    expect(notifications, 1);
    await save;
    settings.removeListener(listener);
    expect(settings.darkMode, isFalse);
    expect(
      (await SharedPreferences.getInstance()).getBool('set_darkMode'),
      isFalse,
    );
  });
}
