import 'package:flutter/material.dart';
import '../controllers/attendance_controller.dart';
import '../controllers/event_controller.dart';
import '../controllers/registration_controller.dart';
import '../core/app_colors.dart';
import '../core/event_helpers.dart';

/// Organizer only: everyone registered for your event, and who has paid.
class RegistrantsPage extends StatelessWidget {
  final String eventId;
  const RegistrantsPage({super.key, required this.eventId});

  Widget _stat(String n, String label) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
              color: AppColors.green50, borderRadius: BorderRadius.circular(14)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(n,
                  style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.green900)),
              Text(label,
                  style: TextStyle(fontSize: 12, color: AppColors.green700)),
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registrants')),
      body: ListenableBuilder(
        listenable: Listenable.merge([
          EventController.instance,
          RegistrationController.instance,
          AttendanceController.instance,
        ]),
        builder: (context, _) {
          final e = EventController.instance.byId(eventId);
          if (e == null || !EventController.instance.isMine(e)) {
            return const Center(child: Text('Only the organizer can see this.'));
          }
          final rc = RegistrationController.instance;
          final list = rc.forEvent(eventId);
          final paid = rc.paidCount(eventId);
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(e.name,
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.green800)),
              const SizedBox(height: 12),
              Row(
                children: [
                  _stat('${list.length}', 'Registered'),
                  const SizedBox(width: 8),
                  _stat('$paid', 'Paid'),
                  if (e.regFee > 0) ...[
                    const SizedBox(width: 8),
                    _stat(formatFee(e.regFee * paid), 'Collected'),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              if (list.isEmpty)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Center(
                      child: Text('No one has registered yet.',
                          style: TextStyle(color: AppColors.green700))),
                ),
              for (final r in list)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Material(
                    color: AppColors.green50,
                    borderRadius: BorderRadius.circular(14),
                    child: ListTile(
                      leading: Icon(
                          AttendanceController.instance.hasCheckedIn(eventId, r.id)
                              ? Icons.how_to_reg
                              : Icons.person_outline,
                          color: AppColors.green600),
                      title: Text(r.name,
                          style: TextStyle(
                              fontWeight: FontWeight.w600, color: AppColors.green900)),
                      subtitle: Text(
                          AttendanceController.instance.hasCheckedIn(eventId, r.id)
                              ? 'Checked in'
                              : (r.paid ? 'Paid · not checked in yet' : 'Payment pending'),
                          style: TextStyle(color: AppColors.green700)),
                      trailing: e.regFee > 0
                          ? Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Switch(
                                  value: r.paid,
                                  onChanged: (v) => rc.setPaid(r.id, v),
                                ),
                                const Text('Paid', style: TextStyle(fontSize: 10)),
                              ],
                            )
                          : null,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
