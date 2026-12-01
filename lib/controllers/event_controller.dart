import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/event_helpers.dart';
import '../models/event_model.dart';
import 'attendance_controller.dart';
import 'auth_controller.dart';
import 'registration_controller.dart';

/// CONTROLLER: all event rules.
class EventController extends ChangeNotifier {
  EventController._();
  static final EventController instance = EventController._();

  List<EventModel> _all = [];
  bool _loading = false;
  String? _error;

  Future<void> init() async {
    await refresh();
  }

  bool get loading => _loading;
  String? get error => _error;

  Future<void> refresh() async {
    if (_me.isEmpty) return;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final rows = await Supabase.instance.client
          .from('events')
          .select('id, owner_id, name, starts_at, venue, description, registration_fee, created_at')
          .order('starts_at', ascending: true)
          .limit(500);
      _all = (rows as List).map((row) {
        final map = Map<String, dynamic>.from(row as Map);
        return EventModel(
          id: map['id'] as String,
          owner: map['owner_id'] as String,
          name: map['name'] as String,
          startsAt: DateTime.parse(map['starts_at'] as String),
          venue: map['venue'] as String? ?? '',
          description: map['description'] as String? ?? '',
          regFee: (map['registration_fee'] as num?)?.toDouble() ?? 0,
          createdAt: DateTime.parse(map['created_at'] as String),
        );
      }).toList();
    } on PostgrestException catch (e) {
      _error = e.message;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  String get _me => AuthController.instance.currentUser?.id ?? '';

  bool isMine(EventModel e) => e.owner == _me;

  /// EVERY event, earliest first. All members can see all events;
  /// only the member who created one can edit or delete it.
  List<EventModel> get events {
    final l = List<EventModel>.from(_all);
    l.sort((a, b) => a.startsAt.compareTo(b.startsAt));
    return l;
  }

  /// Only the events this account created.
  List<EventModel> get myEvents => events.where(isMine).toList();

  List<EventModel> get upcoming {
    final now = DateTime.now();
    return events.where((e) => !e.startsAt.isBefore(now)).toList();
  }

  /// Already started, most recent first.
  List<EventModel> get past {
    final now = DateTime.now();
    return events.where((e) => e.startsAt.isBefore(now)).toList().reversed.toList();
  }

  EventModel? get next => upcoming.isEmpty ? null : upcoming.first;

  /// Events that have started or are happening today, newest first.
  List<EventModel> get held {
    final now = DateTime.now();
    return events
        .where((e) => e.startsAt.isBefore(now) || sameDay(e.startsAt, now))
        .toList()
        .reversed
        .toList();
  }

  /// Same as [held], but only the events this account created.
  List<EventModel> get myHeld => held.where(isMine).toList();

  EventModel? byId(String id) {
    for (final e in _all) {
      if (e.id == id) return e;
    }
    return null;
  }

  /// Event to pre-select on the Attendance tab (your own events only):
  /// today's event, else the next one, else the most recent one.
  EventModel? defaultForAttendance() {
    final now = DateTime.now();
    final mine = myEvents;
    for (final e in mine) {
      if (sameDay(e.startsAt, now)) return e;
    }
    for (final e in mine) {
      if (!e.startsAt.isBefore(now)) return e;
    }
    return mine.isEmpty ? null : mine.last;
  }

  Future<void> add({
    required String name,
    required DateTime startsAt,
    String venue = '',
    String description = '',
    double regFee = 0,
  }) async {
    if (_me.isEmpty) throw StateError('You are not logged in');
    final cleanName = name.trim();
    final cleanVenue = venue.trim();
    final cleanDescription = description.trim();
    if (cleanName.isEmpty || cleanName.length > 200) {
      throw ArgumentError('Invalid event name');
    }
    if (cleanVenue.length > 300 || cleanDescription.length > 5000) {
      throw ArgumentError('Invalid event details');
    }
    if (!regFee.isFinite || regFee < 0 || regFee > 9999999999.99) {
      throw ArgumentError('Invalid registration fee');
    }
    await Supabase.instance.client.from('events').insert({
      'owner_id': _me,
      'name': cleanName,
      'starts_at': startsAt.toUtc().toIso8601String(),
      'venue': cleanVenue,
      'description': cleanDescription,
      'registration_fee': regFee,
    });
    await refresh();
  }

  /// Only the owner can change an event.
  Future<void> update(
    String id, {
    required String name,
    required DateTime startsAt,
    String venue = '',
    String description = '',
    double regFee = 0,
  }) async {
    final existing = byId(id);
    if (existing == null || existing.owner != _me) return;
    if (name.trim().isEmpty) throw ArgumentError('Invalid event name');
    if (!regFee.isFinite || regFee < 0 || regFee > 9999999999.99) {
      throw ArgumentError('Invalid registration fee');
    }
    await Supabase.instance.client.from('events').update({
      'name': name.trim(),
      'starts_at': startsAt.toUtc().toIso8601String(),
      'venue': venue.trim(),
      'description': description.trim(),
      'registration_fee': regFee,
    }).eq('id', id).eq('owner_id', _me);
    await refresh();
  }

  /// Only the owner can delete an event.
  Future<void> delete(String id) async {
    final e = byId(id);
    if (e == null || e.owner != _me) return;
    await Supabase.instance.client.from('events').delete()
        .eq('id', id).eq('owner_id', _me);
    await AttendanceController.instance.refresh();
    await RegistrationController.instance.refresh();
    await refresh();
  }

  // ---- backup ----
  List<Map<String, dynamic>> exportJson() => myEvents.map((e) => e.toJson()).toList();

  Future<void> replaceAll(List<Map<String, dynamic>> list) async {
    await Supabase.instance.client
        .from('events')
        .delete()
        .eq('owner_id', _me);
    for (final j in list.take(500)) {
      await add(
        name: (j['name'] as String?) ?? '',
        startsAt: DateTime.tryParse((j['startsAt'] as String?) ?? '') ??
            DateTime.now(),
        venue: (j['venue'] as String?) ?? '',
        description: (j['description'] as String?) ?? '',
        regFee: (j['regFee'] as num?)?.toDouble() ?? 0,
      );
    }
  }
}
