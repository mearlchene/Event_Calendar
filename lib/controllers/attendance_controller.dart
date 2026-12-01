import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/attendance_model.dart';
import 'auth_controller.dart';
import 'event_controller.dart';

/// CONTROLLER: who attended which event.
class AttendanceController extends ChangeNotifier {
  AttendanceController._();
  static final AttendanceController instance = AttendanceController._();

  List<AttendanceModel> _all = [];

  Future<void> init() async {
    await refresh();
  }

  Future<void> refresh() async {
    final e = EventController.instance;
    if (_me.isEmpty) {
      _all = [];
      notifyListeners();
      return;
    }
    final ownedIds = e.myEvents.map((event) => event.id).toList();
    if (ownedIds.isEmpty) {
      _all = [];
      notifyListeners();
      return;
    }
    final rows = await Supabase.instance.client
        .from('event_attendance')
        .select('id, event_id, recorded_by, registration_id, name, checked_in_at')
        .inFilter('event_id', ownedIds);
    _all = (rows as List).map((row) {
      final map = Map<String, dynamic>.from(row as Map);
      return AttendanceModel(
        id: map['id'] as String,
        owner: map['recorded_by'] as String,
        eventId: map['event_id'] as String,
        name: map['name'] as String,
        regId: map['registration_id'] as String? ?? '',
        checkedInAt: DateTime.parse(map['checked_in_at'] as String),
      );
    }).toList();
    notifyListeners();
  }

  String get _me => AuthController.instance.currentUser?.id ?? '';

  /// People who attended this event, in the order they were added.
  List<AttendanceModel> attendeesFor(String eventId) {
    final list =
        _all.where((a) => a.owner == _me && a.eventId == eventId).toList();
    list.sort((a, b) => a.checkedInAt.compareTo(b.checkedInAt));
    return list;
  }

  int countFor(String eventId) => attendeesFor(eventId).length;

  /// True if this QR ticket was already scanned for this event.
  bool hasCheckedIn(String eventId, String regId) =>
      regId.isNotEmpty &&
      _all.any((a) => a.owner == _me && a.eventId == eventId && a.regId == regId);

  /// Returns an error message, or null if the name was added.
  /// [regId] is set when the person was checked in by scanning a QR ticket.
  Future<String?> add(String eventId, String name, {String regId = ''}) async {
    final n = name.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (n.isEmpty) return 'Please enter a name';
    final exists = hasCheckedIn(eventId, regId) ||
        attendeesFor(eventId).any((a) => a.name.toLowerCase() == n.toLowerCase());
    if (exists) return '$n is already on the list';
    final event = EventController.instance.byId(eventId);
    if (event == null || event.owner != _me) {
      return 'Only the event organizer can record attendance';
    }
    if (regId.isNotEmpty) {
      final reg = await Supabase.instance.client
          .from('event_registrations')
          .select('id, paid')
          .eq('id', regId)
          .eq('event_id', eventId)
          .maybeSingle();
      if (reg == null || reg['paid'] != true) {
        return 'Registration is missing or unpaid';
      }
    }
    try {
      await Supabase.instance.client.from('event_attendance').insert({
        'event_id': eventId,
        'recorded_by': _me,
        'registration_id': regId.isEmpty ? null : regId,
        'name': n,
      });
      await refresh();
    } on PostgrestException catch (e) {
      return e.message;
    }
    return null;
  }

  Future<void> remove(String id) async {
    await Supabase.instance.client.from('event_attendance').delete()
        .eq('id', id)
        .eq('recorded_by', _me);
    await refresh();
  }

  Future<void> removeForEvent(String eventId) async {
    await Supabase.instance.client.from('event_attendance').delete()
        .eq('event_id', eventId);
    await refresh();
  }

  // ---- backup ----
  List<Map<String, dynamic>> exportJson() =>
      _all.where((a) => a.owner == _me).map((a) => a.toJson()).toList();

  Future<void> replaceAll(List<Map<String, dynamic>> list) async {
    await Supabase.instance.client
        .from('event_attendance')
        .delete()
        .eq('recorded_by', _me);
    for (final j in list.take(500)) {
      await add(
        (j['eventId'] as String?) ?? '',
        (j['name'] as String?) ?? '',
        regId: (j['regId'] as String?) ?? '',
      );
    }
  }
}
