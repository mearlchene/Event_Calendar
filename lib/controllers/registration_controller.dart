import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/event_model.dart';
import '../models/registration_model.dart';
import 'auth_controller.dart';
import 'event_controller.dart';

/// CONTROLLER: who registered for which event, who paid, and the QR ticket.
///
/// Flow: member taps Register -> if the event has a fee the organizer marks
/// it paid -> the member's QR ticket appears -> the organizer scans it.
class RegistrationController extends ChangeNotifier {
  RegistrationController._();
  static final RegistrationController instance = RegistrationController._();

  List<RegistrationModel> _all = [];

  Future<void> init() async {
    await refresh();
  }

  Future<void> refresh() async {
    if (_me.isEmpty) {
      _all = [];
      notifyListeners();
      return;
    }
    final rows = await Supabase.instance.client
        .from('event_registrations')
        .select('id, event_id, user_id, name, paid, registered_at');
    _all = (rows as List).map((row) {
      final map = Map<String, dynamic>.from(row as Map);
      return RegistrationModel(
        id: map['id'] as String,
        eventId: map['event_id'] as String,
        userId: map['user_id'] as String,
        name: map['name'] as String,
        paid: map['paid'] as bool,
        registeredAt: DateTime.parse(map['registered_at'] as String),
      );
    }).toList();
    notifyListeners();
  }

  String get _me => AuthController.instance.currentUser?.id ?? '';

  RegistrationModel? byId(String id) {
    for (final r in _all) {
      if (r.id == id) return r;
    }
    return null;
  }

  /// Everyone registered for this event, oldest first.
  List<RegistrationModel> forEvent(String eventId) {
    final l = _all.where((r) => r.eventId == eventId).toList();
    l.sort((a, b) => a.registeredAt.compareTo(b.registeredAt));
    return l;
  }

  /// This account's own registration for the event, or null.
  RegistrationModel? mine(String eventId) {
    for (final r in _all) {
      if (r.eventId == eventId && r.userId == _me) return r;
    }
    return null;
  }

  int paidCount(String eventId) => forEvent(eventId).where((r) => r.paid).length;

  /// Registers the logged-in member. Free events are marked paid right away.
  Future<RegistrationModel?> register(EventModel e) async {
    final existing = mine(e.id);
    if (existing != null) return existing;
    final me = AuthController.instance.currentUser;
    if (me == null) return null;
    final row = await Supabase.instance.client.from('event_registrations').insert({
      'event_id': e.id,
      'user_id': me.id,
      'name': me.fullName.isEmpty ? me.username : me.fullName,
      'paid': e.regFee <= 0,
    }).select('id, event_id, user_id, name, paid, registered_at').maybeSingle();
    if (row == null) return existing;
    await refresh();
    return mine(e.id);
  }

  /// A member can cancel their own registration.
  Future<void> cancel(String regId) async {
    await Supabase.instance.client.from('event_registrations').delete()
        .eq('id', regId).eq('user_id', _me);
    await refresh();
  }

  /// Only the organizer of the event can mark a registration paid / unpaid.
  Future<void> setPaid(String regId, bool paid) async {
    final i = _all.indexWhere((r) => r.id == regId);
    if (i == -1) return;
    final e = EventController.instance.byId(_all[i].eventId);
    if (e == null || e.owner != _me) return;
    await Supabase.instance.client.from('event_registrations').update({
      'paid': paid,
    }).eq('id', regId).eq('event_id', e.id);
    await refresh();
  }

  Future<void> removeForEvent(String eventId) async {
    await Supabase.instance.client.from('event_registrations').delete()
        .eq('event_id', eventId);
    await refresh();
  }

  // ---- QR ticket ----
  /// The text stored inside the QR code.
  static String payloadFor(RegistrationModel r) =>
      jsonEncode({'app': 'YFCRH', 'event': r.eventId, 'reg': r.id});

  /// Reads a scanned QR. Returns {event, reg} or null if it is not ours.
  static Map<String, String>? parsePayload(String raw) {
    try {
      final j = jsonDecode(raw);
      if (j is Map && j['app'] == 'YFCRH' && j['event'] is String && j['reg'] is String) {
        return {'event': j['event'] as String, 'reg': j['reg'] as String};
      }
    } catch (_) {}
    return null;
  }

}
