import 'dart:convert';
import '../core/task_helpers.dart';
import '../models/attendance_model.dart';
import '../models/event_model.dart';
import '../models/task_model.dart';
import 'attendance_controller.dart';
import 'category_controller.dart';
import 'event_controller.dart';
import 'task_controller.dart';

/// CONTROLLER: backup text (export / import) and the attendance CSV report.
class BackupController {
  /// Everything this account has, as text you can save anywhere.
  static String export() => const JsonEncoder.withIndent('  ').convert({
        'app': 'YFC RiseHub',
        'version': 1,
        'exportedAt': DateTime.now().toIso8601String(),
        'categories': CategoryController.instance.names,
        'tasks': TaskController.instance.exportJson(),
        'events': EventController.instance.exportJson(),
        'attendance': AttendanceController.instance.exportJson(),
      });

  /// Replaces this account's data with the backup. Returns an error message,
  /// or null on success. Nothing changes if the backup can't be read.
  static Future<String?> import(String text) async {
    try {
      final data = jsonDecode(text);
      if (data is! Map || data['app'] != 'YFC RiseHub') {
        return 'This is not a YFC RiseHub backup';
      }
      List<Map<String, dynamic>> list(String k) =>
          (data[k] as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
      final tasks = list('tasks');
      final events = list('events');
      final attendance = list('attendance');
      final categories = (data['categories'] as List).map((e) => e as String).toList();
      // check everything first so a bad backup changes nothing
      for (final j in tasks) {
        final task = TaskModel.fromJson({...j, 'owner': 'x'});
        if (task.title.trim().isEmpty || task.title.length > 500 ||
            task.priority < 0 || task.priority > 2 ||
            (task.hasTime && task.dueDate == null)) {
          return 'That backup contains invalid task data';
        }
      }
      for (final j in events) {
        final event = EventModel.fromJson({...j, 'owner': 'x'});
        if (event.name.trim().isEmpty || event.name.length > 200 ||
            event.venue.length > 300 || event.description.length > 5000 ||
            !event.regFee.isFinite || event.regFee < 0 ||
            event.regFee > 9999999999.99) {
          return 'That backup contains invalid event data';
        }
      }
      for (final j in attendance) {
        final attendee = AttendanceModel.fromJson({...j, 'owner': 'x'});
        if (attendee.name.trim().isEmpty || attendee.name.length > 200 ||
            attendee.eventId.trim().isEmpty) {
          return 'That backup contains invalid attendance data';
        }
      }
      await CategoryController.instance.replaceNames(categories);
      await TaskController.instance.replaceAll(tasks);
      await EventController.instance.replaceAll(events);
      await AttendanceController.instance.replaceAll(attendance);
      return null;
    } catch (_) {
      return 'That backup could not be read';
    }
  }

  /// One row per attendee, oldest event first. Opens in Excel or Sheets.
  static String attendanceCsv() {
    String q(String v) => (v.contains(',') || v.contains('"') || v.contains('\n'))
        ? '"${v.replaceAll('"', '""')}"'
        : v;
    final rows = <String>['Event,Date,Time,Venue,Attendee,Checked in'];
    for (final e in EventController.instance.myHeld.reversed) {
      for (final a in AttendanceController.instance.attendeesFor(e.id)) {
        rows.add([
          q(e.name),
          q(formatDate(e.startsAt)),
          formatTime(e.startsAt),
          q(e.venue),
          q(a.name),
          formatTime(a.checkedInAt),
        ].join(','));
      }
    }
    return rows.join('\n');
  }

  static bool get hasAttendance =>
      attendanceCsv().split('\n').length > 1;
}
