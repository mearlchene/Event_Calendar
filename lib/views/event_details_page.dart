import 'package:flutter/material.dart';

import '../controllers/attendance_controller.dart';
import '../controllers/auth_controller.dart';
import '../controllers/event_controller.dart';
import '../controllers/registration_controller.dart';
import '../core/app_colors.dart';
import '../core/event_helpers.dart';
import '../core/task_helpers.dart';
import '../models/event_model.dart';
import '../widgets/delete_dialog.dart';
import 'event_form_page.dart';
import 'registrants_page.dart';
import 'scan_page.dart';
import 'ticket_page.dart';

/// Everyone can open an event. Only the member who created it sees the
/// Edit / Delete / Attendance / Scan tools; other members can register.
class EventDetailsPage extends StatelessWidget {
  final String eventId;
  const EventDetailsPage({super.key, required this.eventId});

  Future<void> _delete(BuildContext context) async {
    final ok = await showDeleteDialog(context, what: 'event');
    if (!ok) return;
    await EventController.instance.delete(eventId);
    if (!context.mounted) return;
    Navigator.pop(context);
  }

  void _open(BuildContext context, Widget page) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => page));

  Widget _line(IconData icon, String text) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Row(
      children: [
        Icon(icon, size: 18, color: AppColors.white),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 15, color: AppColors.white),
          ),
        ),
      ],
    ),
  );

  Widget _tile(IconData icon, String label, String value) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    decoration: BoxDecoration(
      color: AppColors.green50,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      children: [
        Icon(icon, color: AppColors.green600),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.green900,
            ),
          ),
        ),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    ),
  );

  /// What a non-owner sees: register, or open their QR ticket.
  Widget _memberSection(BuildContext context, EventModel e) {
    final rc = RegistrationController.instance;
    final reg = rc.mine(e.id);
    final now = DateTime.now();
    final open = e.startsAt.isAfter(now);
    if (reg == null) {
      if (!open) {
        return Text(
          'Registration is closed for this event.',
          style: TextStyle(color: AppColors.green700),
        );
      }
      return FilledButton.icon(
        onPressed: () async {
          await rc.register(e);
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                e.regFee > 0
                    ? 'Registered! Pay ${formatFee(e.regFee)} to the organizer to get your QR ticket.'
                    : 'Registered! Your QR ticket is ready.',
              ),
            ),
          );
        },
        icon: const Icon(Icons.how_to_reg),
        label: Text(
          e.regFee > 0
              ? 'Register · ${formatFee(e.regFee)}'
              : 'Register · Free',
        ),
      );
    }
    final checkedIn = AttendanceController.instance.hasCheckedIn(e.id, reg.id);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _tile(
          reg.paid ? Icons.check_circle_outline : Icons.hourglass_top,
          'My registration',
          checkedIn ? 'Checked in' : (reg.paid ? 'Ready' : 'Payment pending'),
        ),
        FilledButton.icon(
          onPressed: () => _open(context, TicketPage(eventId: e.id)),
          icon: const Icon(Icons.qr_code_2),
          label: Text(reg.paid ? 'View my QR ticket' : 'View my ticket'),
        ),
        if (!checkedIn)
          TextButton(
            onPressed: () => rc.cancel(reg.id),
            child: const Text('Cancel registration'),
          ),
      ],
    );
  }

  /// What the owner sees.
  Widget _ownerSection(BuildContext context, EventModel e) {
    final count = AttendanceController.instance.countFor(e.id);
    final regs = RegistrationController.instance.forEvent(e.id).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _tile(Icons.app_registration, 'Registered', '$regs'),
        _tile(Icons.how_to_reg, 'Attendance', '$count attended'),
        const SizedBox(height: 8),
        FilledButton.icon(
          onPressed: () => _open(context, ScanPage(eventId: e.id)),
          icon: const Icon(Icons.qr_code_scanner),
          label: const Text('Scan QR for attendance'),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () => _open(context, RegistrantsPage(eventId: e.id)),
          icon: const Icon(Icons.groups_outlined),
          label: const Text('Registrants & payments'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        EventController.instance,
        AttendanceController.instance,
        RegistrationController.instance,
      ]),
      builder: (context, _) {
        final e = EventController.instance.byId(eventId);
        if (e == null) return const Scaffold(); // just deleted
        final mine = EventController.instance.isMine(e);
        return Scaffold(
          appBar: AppBar(
            title: const Text('Event details'),
            // Edit / delete icons exist only for the event's creator.
            actions: [
              if (mine) ...[
                IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  tooltip: 'Edit',
                  onPressed: () => _open(context, EventFormPage(event: e)),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  tooltip: 'Delete',
                  onPressed: () => _delete(context),
                ),
              ],
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.green600,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'YFC EVENT',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                        color: AppColors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      e.name,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.white,
                      ),
                    ),
                    const SizedBox(height: 6),
                    _line(
                      Icons.calendar_today,
                      '${weekdayShort(e.startsAt)}, ${formatDate(e.startsAt)}',
                    ),
                    _line(Icons.access_time, formatTime(e.startsAt)),
                    if (e.venue.isNotEmpty)
                      _line(Icons.place_outlined, e.venue),
                    _line(
                      Icons.payments_outlined,
                      'Registration: ${formatFee(e.regFee)}',
                    ),
                    _line(
                      Icons.person_outline,
                      mine
                          ? 'Created by you'
                          : 'Organized by ${AuthController.instance.nameOf(e.owner)}',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'About',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: AppColors.green800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                e.description.isEmpty ? 'No description.' : e.description,
                style: TextStyle(color: AppColors.green700),
              ),
              const SizedBox(height: 18),
              if (mine)
                _ownerSection(context, e)
              else
                _memberSection(context, e),
            ],
          ),
        );
      },
    );
  }
}
