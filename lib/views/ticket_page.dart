import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../controllers/event_controller.dart';
import '../controllers/registration_controller.dart';
import '../core/app_colors.dart';
import '../core/event_helpers.dart';
import '../core/task_helpers.dart';

/// The member's QR ticket for one event. Show this to the organizer.
/// The QR only appears once the registration is paid (or the event is free).
class TicketPage extends StatelessWidget {
  final String eventId;
  const TicketPage({super.key, required this.eventId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My ticket')),
      body: ListenableBuilder(
        listenable:
            Listenable.merge([EventController.instance, RegistrationController.instance]),
        builder: (context, _) {
          final e = EventController.instance.byId(eventId);
          final r = RegistrationController.instance.mine(eventId);
          if (e == null || r == null) {
            return const Center(child: Text('No ticket for this event.'));
          }
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.green50,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.green200, width: 2),
                ),
                child: Column(
                  children: [
                    Text(e.name,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.green800)),
                    const SizedBox(height: 4),
                    Text('${weekdayShort(e.startsAt)}, ${formatDate(e.startsAt)} · ${formatTime(e.startsAt)}',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.green700)),
                    if (e.venue.isNotEmpty)
                      Text(e.venue,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppColors.green700)),
                    const SizedBox(height: 18),
                    if (r.paid)
                      QrImageView(
                        data: RegistrationController.payloadFor(r),
                        size: 230,
                        backgroundColor: Colors.white,
                      )
                    else
                      Container(
                        width: 230,
                        height: 230,
                        alignment: Alignment.center,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                            color: AppColors.green50,
                            borderRadius: BorderRadius.circular(16)),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.lock_outline,
                                size: 44, color: AppColors.green600),
                            const SizedBox(height: 8),
                            Text(
                                'Pay the ${formatFee(e.regFee)} registration fee to the organizer to unlock your QR code.',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: AppColors.green800)),
                          ],
                        ),
                      ),
                    const SizedBox(height: 18),
                    Text(r.name,
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.green900)),
                    const SizedBox(height: 6),
                    Chip(
                      avatar: Icon(r.paid ? Icons.check_circle : Icons.hourglass_top,
                          size: 18,
                          color: r.paid ? AppColors.green600 : const Color(0xFFB26A00)),
                      label: Text(r.paid
                          ? (e.regFee > 0 ? 'Paid · ${formatFee(e.regFee)}' : 'Free event')
                          : 'Payment pending'),
                    ),
                  ],
                ),
              ),
              if (r.paid) ...[
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () async {
                    await Clipboard.setData(
                        ClipboardData(text: RegistrationController.payloadFor(r)));
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text('Ticket code copied')));
                  },
                  icon: const Icon(Icons.copy),
                  label: const Text('Copy code'),
                ),
              ],
              const SizedBox(height: 14),
              Text(
                  'Show this QR code at the entrance. The organizer scans it and your name is checked in.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.green700)),
            ],
          );
        },
      ),
    );
  }
}
