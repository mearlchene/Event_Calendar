import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/task_model.dart';
import 'auth_controller.dart';

/// CONTROLLER: all task rules. Views listen to it and rebuild automatically.
class TaskController extends ChangeNotifier {
  TaskController._();
  static final TaskController instance = TaskController._();

  List<TaskModel> _all = [];
  bool _loading = false;
  String? _error;

  Future<void> init() async {
    await refresh();
  }

  bool get loading => _loading;
  String? get error => _error;

  String get _me => AuthController.instance.currentUser?.id ?? '';

  Future<void> refresh() async {
    final userId = _me;
    if (userId.isEmpty) {
      _all = [];
      notifyListeners();
      return;
    }
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final rows = await Supabase.instance.client
          .from('tasks')
          .select(
            'id, owner_id, category_id, title, priority, due_at, has_time, notify, done, created_at, completed_at',
          )
          .eq('owner_id', userId)
          .order('due_at', ascending: true)
          .limit(500);
      _all = (rows as List).map((row) {
        final map = Map<String, dynamic>.from(row as Map);
        return TaskModel(
          id: map['id'] as String,
          owner: map['owner_id'] as String,
          title: map['title'] as String,
          category: map['category_id'] as String,
          priority: map['priority'] as int,
          dueDate: map['due_at'] == null
              ? null
              : DateTime.parse(map['due_at'] as String),
          hasTime: map['has_time'] as bool,
          notify: map['notify'] as bool,
          done: map['done'] as bool,
          createdAt: DateTime.parse(map['created_at'] as String),
          completedAt: map['completed_at'] == null
              ? null
              : DateTime.parse(map['completed_at'] as String),
        );
      }).toList();
    } on PostgrestException catch (e) {
      _error = e.message;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Only the logged-in account's tasks, sorted by due date (no date last).
  List<TaskModel> get tasks {
    final list = _all.where((t) => t.owner == _me).toList();
    list.sort((a, b) {
      if (a.dueDate == null && b.dueDate == null) return 0;
      if (a.dueDate == null) return 1;
      if (b.dueDate == null) return -1;
      return a.dueDate!.compareTo(b.dueDate!);
    });
    return list;
  }

  TaskModel? byId(String id) {
    for (final t in _all) {
      if (t.id == id && t.owner == _me) return t;
    }
    return null;
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  List<TaskModel> get today {
    final now = DateTime.now();
    return tasks
        .where((t) => t.dueDate != null && _sameDay(t.dueDate!, now))
        .toList();
  }

  List<TaskModel> get upcoming {
    final now = DateTime.now();
    final startTomorrow = DateTime(now.year, now.month, now.day + 1);
    return tasks
        .where((t) => t.dueDate != null && !t.dueDate!.isBefore(startTomorrow))
        .toList();
  }

  /// No date, or the date has already passed.
  List<TaskModel> get others {
    final now = DateTime.now();
    final startToday = DateTime(now.year, now.month, now.day);
    return tasks
        .where((t) => t.dueDate == null || t.dueDate!.isBefore(startToday))
        .toList();
  }

  List<TaskModel> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return tasks;
    return tasks.where((t) => t.title.toLowerCase().contains(q)).toList();
  }

  Future<void> add({
    required String title,
    required String category,
    required int priority,
    DateTime? dueDate,
    bool hasTime = false,
    bool notify = false,
  }) async {
    if (_me.isEmpty) throw StateError('You are not logged in');
    if (title.trim().isEmpty) throw ArgumentError('Task title is required');
    if (priority < 0 || priority > 2) throw ArgumentError('Invalid priority');
    if (hasTime && dueDate == null) {
      throw ArgumentError('A due date is required');
    }
    try {
      await Supabase.instance.client.from('tasks').insert({
        'owner_id': _me,
        'category_id': category,
        'title': title.trim(),
        'priority': priority,
        'due_at': dueDate?.toUtc().toIso8601String(),
        'has_time': hasTime,
        'notify': notify,
      });
      await refresh();
    } on PostgrestException catch (e) {
      _error = e.message;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> toggleDone(String id) async {
    final task = byId(id);
    if (task == null) return;
    final nowDone = !task.done;
    await Supabase.instance.client
        .from('tasks')
        .update({
          'done': nowDone,
          'completed_at': nowDone
              ? DateTime.now().toUtc().toIso8601String()
              : null,
        })
        .eq('id', id)
        .eq('owner_id', _me);
    await refresh();
  }

  Future<void> setNotify(String id, bool value) async {
    await Supabase.instance.client
        .from('tasks')
        .update({'notify': value})
        .eq('id', id)
        .eq('owner_id', _me);
    await refresh();
  }

  Future<void> delete(String id) async {
    await Supabase.instance.client
        .from('tasks')
        .delete()
        .eq('id', id)
        .eq('owner_id', _me);
    await refresh();
  }

  // ---- used by the Category screen ----
  int totalIn(String category) =>
      tasks.where((t) => t.category == category).length;
  int doneIn(String category) =>
      tasks.where((t) => t.category == category && t.done).length;

  /// Rename a category, or move its tasks into another one.
  Future<void> renameCategory(String from, String to) async {
    await Supabase.instance.client
        .from('tasks')
        .update({'category_id': to})
        .eq('owner_id', _me)
        .eq('category_id', from);
    await refresh();
  }

  // ---- used by the Progress screen ----
  /// Tasks completed on each of the 7 days starting at [weekStart] (a Sunday).
  List<int> completedPerDay(DateTime weekStart) {
    final counts = List<int>.filled(7, 0);
    final start = DateTime.utc(weekStart.year, weekStart.month, weekStart.day);
    for (final t in tasks) {
      if (!t.done) continue;
      final d = t.completedAt ?? t.createdAt;
      final i = DateTime.utc(d.year, d.month, d.day).difference(start).inDays;
      if (i >= 0 && i < 7) counts[i]++;
    }
    return counts;
  }

  // ---- backup ----
  List<Map<String, dynamic>> exportJson() =>
      tasks.map((t) => t.toJson()).toList();

  Future<void> replaceAll(List<Map<String, dynamic>> list) async {
    await Supabase.instance.client.from('tasks').delete().eq('owner_id', _me);
    for (final j in list.take(500)) {
      final title = (j['title'] as String?)?.trim() ?? '';
      if (title.isEmpty) continue;
      await add(
        title: title,
        category: (j['category'] as String?) ?? 'personal',
        priority: (j['priority'] as int?)?.clamp(0, 2) ?? 0,
        dueDate: j['dueDate'] == null
            ? null
            : DateTime.tryParse(j['dueDate'] as String),
        hasTime: j['hasTime'] as bool? ?? false,
      );
    }
  }
}
