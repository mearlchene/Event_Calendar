import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/event_helpers.dart';
import '../core/task_helpers.dart';
import '../models/notification_model.dart';
import 'event_controller.dart';
import 'settings_controller.dart';
import 'task_controller.dart';
import 'attendance_controller.dart';
import 'auth_controller.dart';

/// CONTROLLER: the in-app notification list, built from your tasks, events
/// and attendance. Only the "read" marks are saved.
class NotificationController extends ChangeNotifier {
  NotificationController._();
  static final NotificationController instance = NotificationController._();

  static const _key = 'readNotifications';

  late SharedPreferences _prefs;
  Set<String> _read = {};
  Timer? _refreshTimer;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    await reload();
    _refreshTimer ??= Timer.periodic(
      const Duration(minutes: 1),
      (_) => notifyListeners(),
    );
  }

  Future<void> reload() async {
    _read = (_prefs.getStringList(_readKey) ?? []).toSet();
    notifyListeners();
  }

  String get _readKey {
    final userId = AuthController.instance.currentUser?.id;
    return userId == null || userId.isEmpty ? _key : '$_key:$userId';
  }

  List<AppNotification> get items {
    final now = DateTime.now();
    final s = SettingsController.instance;
    final out = <AppNotification>[];

    if (s.taskReminders) {
      final lead = Duration(minutes: s.remindBeforeMinutes);
      for (final t in TaskController.instance.tasks) {
        if (t.done || !t.notify || t.dueDate == null) continue;
        final raw = t.dueDate!;
        final due = t.hasTime
            ? raw
            : DateTime(raw.year, raw.month, raw.day, 23, 59);
        if (due.isBefore(now)) {
          out.add(
            AppNotification(
              id: 'task:${t.id}:late',
              kind: NotificationKind.task,
              title: 'Task overdue',
              body: '${t.title} was due ${formatDate(raw)}',
              time: due,
            ),
          );
        } else if (due.difference(now) <= lead ||
            (!t.hasTime && sameDay(raw, now))) {
          out.add(
            AppNotification(
              id: 'task:${t.id}:soon',
              kind: NotificationKind.task,
              title: 'Task due soon',
              body: t.hasTime
                  ? '${t.title} is due at ${formatTime(raw)}'
                  : '${t.title} is due today',
              time: due,
            ),
          );
        }
      }
    }

    if (s.eventAlerts) {
      for (final e in EventController.instance.upcoming) {
        if (e.startsAt.difference(now) > const Duration(days: 7)) break;
        out.add(
          AppNotification(
            id: 'event:${e.id}',
            kind: NotificationKind.event,
            title: 'Event reminder',
            body: '${e.name} starts ${relativeLabel(e.startsAt)}',
            time: e.startsAt,
          ),
        );
      }
      for (final e in EventController.instance.myHeld) {
        if (now.difference(e.startsAt) > const Duration(days: 7)) continue;
        final n = AttendanceController.instance.countFor(e.id);
        if (n == 0) continue;
        out.add(
          AppNotification(
            id: 'att:${e.id}',
            kind: NotificationKind.attendance,
            title: 'Attendance saved',
            body: '$n attended ${e.name}',
            time: e.startsAt,
          ),
        );
      }
    }

    out.sort(
      (a, b) =>
          a.time.difference(now).abs().compareTo(b.time.difference(now).abs()),
    );
    return out;
  }

  bool isRead(String id) => _read.contains(id);
  int get unreadCount => items.where((n) => !_read.contains(n.id)).length;

  Future<void> markRead(String id) async {
    if (_read.add(id)) await _save();
  }

  Future<void> markAllRead() async {
    _read.addAll(items.map((n) => n.id));
    await _save();
  }

  Future<void> _save() async {
    await _prefs.setStringList(_readKey, _read.toList());
    notifyListeners();
  }
}
